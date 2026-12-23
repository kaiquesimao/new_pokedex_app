export const ASSETLINKS_PAYLOAD = [
  {
    relation: ['delegate_permission/common.handle_all_urls'],
    target: {
      namespace: 'android_app',
      package_name: 'com.kaiquesimao.pokedex',
      sha256_cert_fingerprints: [
        '91:3C:E7:EF:E0:C6:8C:12:B6:3E:2D:AC:CD:22:18:CD:43:D1:CE:0F:9A:B6:B7:5E:09:30:15:1A:6C:0A:30:B2',
        '43:B2:EF:65:D1:CC:A1:57:32:5B:D8:A3:B2:B8:49:33:EE:AE:7E:E1:34:A2:D6:07:43:70:65:DC:73:F2:75:A4',
        'E2:76:2C:6E:65:63:68:A6:EF:0F:E9:9C:E3:2C:F1:58:A7:01:C0:9F:84:AA:31:5A:6C:90:EF:69:32:1F:7E:D4',
        '6C:5E:7C:F7:2C:C9:80:34:4C:8D:F7:0A:30:1D:EC:FB:AB:77:A5:2F:05:83:A6:50:16:D6:D2:DE:2F:39:C7:D4',
      ],
    },
  },
];

const ASSETLINKS_HEADERS = {
  'Content-Type': 'application/json; charset=utf-8',
  'Cache-Control': 'public, max-age=3600',
};

export function onRequestGet(): Response {
  return new Response(`${JSON.stringify(ASSETLINKS_PAYLOAD, null, 2)}\n`, {
    status: 200,
    headers: ASSETLINKS_HEADERS,
  });
}

export function onRequestHead(): Response {
  return new Response(null, {
    status: 200,
    headers: ASSETLINKS_HEADERS,
  });
}
