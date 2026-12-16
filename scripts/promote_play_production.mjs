import { createSign } from 'node:crypto';
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const MAX_RELEASE_NOTES_LENGTH = 500;
const ANDROID_PUBLISHER_SCOPE =
  'https://www.googleapis.com/auth/androidpublisher';
const DEFAULT_TOKEN_URI = 'https://oauth2.googleapis.com/token';
const VALID_STATUSES = new Set(['completed', 'draft', 'inProgress']);

function parsePubspecVersion(pubspecPath) {
  const content = readFileSync(pubspecPath, 'utf8');
  const match = content.match(
    /^version:\s*(\d+\.\d+\.\d+)\+(\d+)\s*$/m,
  );
  if (!match) {
    throw new Error(
      `Could not parse "version: x.y.z+build" from ${pubspecPath}`,
    );
  }
  return {
    versionName: match[1],
    versionCode: Number.parseInt(match[2], 10),
    fullVersion: `${match[1]}+${match[2]}`,
  };
}

function loadReleaseNotes(storeDir, versionCode) {
  if (!existsSync(storeDir)) {
    throw new Error(`Google Play store directory not found: ${storeDir}`);
  }

  const locales = readdirSync(storeDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .sort();

  const releaseNotes = [];
  for (const locale of locales) {
    const filePath = join(
      storeDir,
      locale,
      'changelogs',
      `${versionCode}.txt`,
    );
    if (!existsSync(filePath)) continue;

    const text = readFileSync(filePath, 'utf8').trim();
    if (!text) continue;

    if (text.length > MAX_RELEASE_NOTES_LENGTH) {
      throw new Error(
        `Changelog ${filePath} is ${text.length} chars (Play Store max is ${MAX_RELEASE_NOTES_LENGTH})`,
      );
    }

    releaseNotes.push({ language: locale, text });
  }

  if (releaseNotes.length === 0) {
    throw new Error(
      `No non-empty Play Store changelogs found for versionCode ${versionCode} in ${storeDir}/*/changelogs/${versionCode}.txt`,
    );
  }

  return releaseNotes;
}

function base64UrlEncode(input) {
  const buffer = typeof input === 'string' ? Buffer.from(input, 'utf8') : input;
  return buffer.toString('base64url');
}

function createServiceAccountAssertion(serviceAccount) {
  const now = Math.floor(Date.now() / 1000);
  const tokenUri = serviceAccount.token_uri || DEFAULT_TOKEN_URI;

  const header = base64UrlEncode(
    JSON.stringify({ alg: 'RS256', typ: 'JWT' }),
  );
  const payload = base64UrlEncode(
    JSON.stringify({
      iss: serviceAccount.client_email,
      scope: ANDROID_PUBLISHER_SCOPE,
      aud: tokenUri,
      iat: now,
      exp: now + 3600,
    }),
  );

  const signingInput = `${header}.${payload}`;
  const signer = createSign('RSA-SHA256');
  signer.update(signingInput);
  signer.end();
  const signature = signer.sign(serviceAccount.private_key, 'base64url');

  return { assertion: `${signingInput}.${signature}`, tokenUri };
}

async function fetchAccessToken(serviceAccountJson) {
  let serviceAccount;
  try {
    serviceAccount = JSON.parse(serviceAccountJson);
  } catch (error) {
    throw new Error(
      `PLAY_SERVICE_ACCOUNT_JSON is not valid JSON: ${error.message}`,
    );
  }

  if (!serviceAccount.client_email || !serviceAccount.private_key) {
    throw new Error(
      'PLAY_SERVICE_ACCOUNT_JSON is missing client_email or private_key',
    );
  }

  const { assertion, tokenUri } =
    createServiceAccountAssertion(serviceAccount);
  const body = new URLSearchParams({
    grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
    assertion,
  });

  const response = await fetch(tokenUri, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body,
  });

  const text = await response.text();
  if (!response.ok) {
    throw new Error(
      `OAuth2 token request failed (${response.status}): ${text}`,
    );
  }

  const parsed = JSON.parse(text);
  if (!parsed.access_token) {
    throw new Error('OAuth2 token response did not contain access_token');
  }

  return parsed.access_token;
}

async function playApiRequest(url, { method = 'GET', accessToken, body } = {}) {
  const headers = {
    Authorization: `Bearer ${accessToken}`,
  };
  let serializedBody;
  if (body !== undefined) {
    headers['Content-Type'] = 'application/json';
    serializedBody = JSON.stringify(body);
  }

  const response = await fetch(url, {
    method,
    headers,
    body: serializedBody,
  });

  const text = await response.text();
  if (!response.ok) {
    throw new Error(
      `Google Play API ${method} ${url} failed (${response.status}): ${text}`,
    );
  }

  return text ? JSON.parse(text) : {};
}

async function main() {
  const packageName = (
    process.env.PACKAGE_NAME || 'com.kaiquesimao.pokedex'
  ).trim();
  const targetTrack = (process.env.TARGET_TRACK || 'production').trim();
  const releaseStatus = (process.env.RELEASE_STATUS || 'completed').trim();
  const rawVersionCode = (process.env.VERSION_CODE || '').trim();
  const rawReleaseName = (process.env.RELEASE_NAME || '').trim();
  const rawUserFraction = (process.env.USER_FRACTION || '').trim();
  const dryRun = (process.env.DRY_RUN || '').trim().toLowerCase() === 'true';

  if (!VALID_STATUSES.has(releaseStatus)) {
    throw new Error(
      `Invalid RELEASE_STATUS "${releaseStatus}". Expected one of: ${Array.from(VALID_STATUSES).join(', ')}`,
    );
  }

  let userFraction;
  if (releaseStatus === 'inProgress') {
    const parsedFraction = Number.parseFloat(rawUserFraction);
    if (
      !rawUserFraction ||
      !Number.isFinite(parsedFraction) ||
      parsedFraction <= 0 ||
      parsedFraction >= 1
    ) {
      throw new Error(
        `USER_FRACTION must be a number strictly between 0 and 1 when RELEASE_STATUS is "inProgress" (got "${rawUserFraction}")`,
      );
    }
    userFraction = parsedFraction;
  } else if (rawUserFraction) {
    throw new Error(
      `USER_FRACTION is only valid when RELEASE_STATUS is "inProgress" (got status="${releaseStatus}", fraction="${rawUserFraction}")`,
    );
  }

  const pubspec = parsePubspecVersion('pubspec.yaml');
  let versionCode;
  if (rawVersionCode) {
    if (!/^\d+$/.test(rawVersionCode)) {
      throw new Error(
        `VERSION_CODE must be a positive integer (got "${rawVersionCode}")`,
      );
    }
    versionCode = Number.parseInt(rawVersionCode, 10);
  } else {
    versionCode = pubspec.versionCode;
  }

  if (versionCode < 1) {
    throw new Error(`VERSION_CODE must be >= 1 (got ${versionCode})`);
  }

  const releaseName =
    rawReleaseName ||
    (versionCode === pubspec.versionCode
      ? pubspec.fullVersion
      : String(versionCode));

  const releaseNotes = loadReleaseNotes('store/google_play', versionCode);

  const releasePayload = {
    name: releaseName,
    versionCodes: [String(versionCode)],
    status: releaseStatus,
    releaseNotes,
  };
  if (userFraction !== undefined) {
    releasePayload.userFraction = userFraction;
  }

  const trackBody = {
    track: targetTrack,
    releases: [releasePayload],
  };

  console.log(`Package:      ${packageName}`);
  console.log(`Track:        ${targetTrack}`);
  console.log(`Version code: ${versionCode}`);
  console.log(`Release name: ${releaseName}`);
  console.log(`Status:       ${releaseStatus}`);
  if (userFraction !== undefined) {
    console.log(`Rollout:      ${userFraction}`);
  }
  console.log('Release notes:');
  for (const note of releaseNotes) {
    console.log(`  - ${note.language}: ${note.text.length}/${MAX_RELEASE_NOTES_LENGTH} chars`);
  }

  if (dryRun) {
    console.log('\nDRY_RUN=true — track update payload:');
    console.log(JSON.stringify(trackBody, null, 2));
    return;
  }

  const serviceAccountJson = (
    process.env.PLAY_SERVICE_ACCOUNT_JSON || ''
  ).trim();
  if (!serviceAccountJson) {
    throw new Error(
      'Missing PLAY_SERVICE_ACCOUNT_JSON environment variable',
    );
  }

  const accessToken = await fetchAccessToken(serviceAccountJson);
  const baseUrl = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${encodeURIComponent(packageName)}`;

  console.log('\nCreating Google Play edit...');
  const edit = await playApiRequest(`${baseUrl}/edits`, {
    method: 'POST',
    accessToken,
    body: {},
  });
  const editId = edit.id;
  if (!editId) {
    throw new Error('Google Play edits.insert did not return an edit id');
  }
  console.log(`Edit created: ${editId}`);

  console.log(`Verifying bundle versionCode ${versionCode} exists in Play...`);
  const bundlesResponse = await playApiRequest(
    `${baseUrl}/edits/${encodeURIComponent(editId)}/bundles`,
    { accessToken },
  );
  const bundles = bundlesResponse.bundles || [];
  const found = bundles.some(
    (bundle) => String(bundle.versionCode) === String(versionCode),
  );
  if (!found) {
    const availableCodes = bundles
      .map((bundle) => bundle.versionCode)
      .sort((a, b) => Number(a) - Number(b))
      .join(', ');
    throw new Error(
      `Bundle versionCode ${versionCode} was not found in Google Play (available: [${availableCodes}]). Wait for "Release Android" to finish uploading this build before promoting it.`,
    );
  }

  console.log(`Updating track "${targetTrack}"...`);
  const trackResult = await playApiRequest(
    `${baseUrl}/edits/${encodeURIComponent(editId)}/tracks/${encodeURIComponent(targetTrack)}`,
    {
      method: 'PUT',
      accessToken,
      body: trackBody,
    },
  );
  console.log(
    `Track "${trackResult.track || targetTrack}" updated for versionCode ${versionCode}.`,
  );

  console.log(`Committing edit ${editId}...`);
  const committed = await playApiRequest(
    `${baseUrl}/edits/${encodeURIComponent(editId)}:commit`,
    {
      method: 'POST',
      accessToken,
    },
  );
  console.log(
    `Edit ${committed.id || editId} committed successfully to "${targetTrack}".`,
  );
}

main().catch((error) => {
  console.error(`Error: ${error.message}`);
  process.exit(1);
});
