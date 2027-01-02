// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get navPokedex => 'PokeData';

  @override
  String get navRegions => 'Regiões';

  @override
  String get navFavorites => 'Favoritos';

  @override
  String get navAccount => 'Conta';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get navGame => 'Jogo';

  @override
  String get profileHelpLanguageQuestion => 'Como alterar o idioma?';

  @override
  String get profileHelpLanguageAnswer =>
      'Em Ajustes → Idioma, toque em \"Idioma do app\" para alternar entre português e inglês.';

  @override
  String get typeNormal => 'Normal';

  @override
  String get typeFire => 'Fogo';

  @override
  String get typeWater => 'Água';

  @override
  String get typeElectric => 'Elétrico';

  @override
  String get typeGrass => 'Grama';

  @override
  String get typeIce => 'Gelo';

  @override
  String get typeFighting => 'Lutador';

  @override
  String get typePoison => 'Veneno';

  @override
  String get typeGround => 'Terra';

  @override
  String get typeFlying => 'Voador';

  @override
  String get typePsychic => 'Psíquico';

  @override
  String get typeBug => 'Inseto';

  @override
  String get typeRock => 'Pedra';

  @override
  String get typeGhost => 'Fantasma';

  @override
  String get typeDragon => 'Dragão';

  @override
  String get typeDark => 'Sombrio';

  @override
  String get typeSteel => 'Aço';

  @override
  String get typeFairy => 'Fada';

  @override
  String get offlineBannerMessage =>
      'Você está offline. Mostrando Pokémon salvos no dispositivo.';

  @override
  String get offlineEmptyTitleConnectivity => 'Sem conexão';

  @override
  String get offlineEmptyTitleError => 'Erro ao carregar';

  @override
  String get offlineRetryButton => 'Tentar novamente';

  @override
  String get searchHint => 'Procurar Pokémon...';

  @override
  String get otpCodeSemanticsPrefix => 'Código de verificação de ';

  @override
  String get otpCodeSemanticsSuffix => ' dígitos';

  @override
  String get otpResendSemantics => 'Reenviar código de verificação';

  @override
  String get otpResendButton => 'Reenviar código';

  @override
  String get authInvalidEmail => 'E-mail inválido';

  @override
  String get authUserDisabled => 'Conta desativada';

  @override
  String get authUserNotFoundSignIn =>
      'Não encontramos uma conta com este e-mail. Crie uma conta para continuar.';

  @override
  String get authUserNotFound => 'Usuário não encontrado';

  @override
  String get authWrongPassword =>
      'Senha incorreta. Tente novamente ou use \"Esqueci minha senha\".';

  @override
  String get authEmailAlreadyInUse => 'Este e-mail já está em uso.';

  @override
  String get authEmailAlreadyInUseGoogle =>
      'Este e-mail já está em uso com Google. Use \"Já tenho uma conta\" e entre com Google.';

  @override
  String get authEmailAlreadyInUseApple =>
      'Este e-mail já está em uso com Apple. Use \"Já tenho uma conta\" e entre com Apple.';

  @override
  String get authWeakPassword => 'Use entre 6 e 4096 caracteres.';

  @override
  String get authTooManyRequests =>
      'Muitas tentativas. Tente novamente mais tarde';

  @override
  String get authNetworkRequestFailed => 'Sem conexão. Verifique sua internet';

  @override
  String get authRequiresRecentLogin => 'Faça login novamente para continuar';

  @override
  String get authInvalidCredentialEmailSignIn =>
      'E-mail ou senha incorretos. Se você ainda não tem conta, toque em \"Criar conta\".';

  @override
  String get authInvalidCredentialOauth =>
      'Falha ao entrar. Se o problema continuar, verifique SHA-1/SHA-256 no Firebase e baixe o google-services.json novamente.';

  @override
  String get authAccountExistsWithDifferentCredential =>
      'Este e-mail já está cadastrado com outro método de login. Use Google, Apple ou o método original.';

  @override
  String get authOperationNotAllowed =>
      'Este método de login não está habilitado no Firebase';

  @override
  String get authGenericError => 'Erro de autenticação';

  @override
  String get authCreateAccountTitle => 'Criar conta';

  @override
  String get authEmailLabel => 'E-mail';

  @override
  String get authPasswordLabel => 'Senha';

  @override
  String get authNameLabel => 'Nome';

  @override
  String get authRegisterHeadlineEmail => 'Qual é o seu e-mail?';

  @override
  String get authRegisterHeadlinePassword => 'Crie uma senha';

  @override
  String get authRegisterHeadlineName => 'Como podemos te chamar?';

  @override
  String get authRegisterSubtitleEmail => 'Use um endereço de e-mail válido.';

  @override
  String get authRegisterSubtitleName =>
      'Este nome aparecerá no seu perfil de treinador.';

  @override
  String get authContinueButton => 'Continuar';

  @override
  String get authLoadingFinalizingRegistration => 'Finalizando cadastro...';

  @override
  String get authLoadingWait => 'Aguarde...';

  @override
  String get authVerifyEmailTitle => 'Confirmar e-mail';

  @override
  String get authVerifyEmailHeadline => 'Confirme seu e-mail';

  @override
  String authVerifyEmailLinkSent(Object email) {
    return 'Enviamos um link de verificação para $email. Abra o e-mail, confirme o link e volte aqui para continuar.';
  }

  @override
  String authVerifyEmailCodeSent(Object email) {
    return 'Enviamos um código de 6 dígitos para $email.';
  }

  @override
  String get authVerifyEmailAlreadyConfirmedButton => 'Já confirmei no e-mail';

  @override
  String get authVerifyEmailResendEmail => 'Reenviar e-mail';

  @override
  String get authVerifyEmailResentEmail => 'Um novo e-mail foi enviado.';

  @override
  String get authVerifyEmailResentCode => 'Um novo código foi enviado.';

  @override
  String get authVerifyEmailCreatingAccount => 'Criando conta...';

  @override
  String get authVerifyEmailVerifying => 'Verificando...';

  @override
  String get authForgotCodeResentSnackbar => 'Código reenviado.';

  @override
  String get authForgotAppBarSuccess => 'Senha redefinida';

  @override
  String get authForgotAppBarEmailSent => 'E-mail enviado';

  @override
  String get authForgotAppBarDefault => 'Recuperar senha';

  @override
  String get authForgotHeadlineEmail => 'Esqueceu sua senha?';

  @override
  String get authForgotHeadlineOtp => 'Confirme o código';

  @override
  String get authForgotHeadlineNewPassword => 'Crie uma nova senha';

  @override
  String get authForgotSubtitleEmail =>
      'Informe seu e-mail para receber um código de verificação.';

  @override
  String authForgotSubtitleOtp(Object email) {
    return 'Digite o código de 6 dígitos enviado para $email.';
  }

  @override
  String get authForgotNewPasswordLabel => 'Nova senha';

  @override
  String get authForgotConfirmNewPasswordLabel => 'Confirmar nova senha';

  @override
  String get authForgotPrimaryButtonEmail => 'Enviar código';

  @override
  String get authForgotPrimaryButtonNewPassword => 'Salvar nova senha';

  @override
  String get authProcessing => 'Processando...';

  @override
  String get authLoginTitle => 'Entrar';

  @override
  String get authLoginHeadline => 'Entre com seu e-mail';

  @override
  String get authLoginInstructions =>
      'Use o e-mail e a senha cadastrados no app. Contas criadas com Google ou Apple devem entrar por esses botões.';

  @override
  String get authForgotPasswordText => 'Esqueci minha senha';

  @override
  String get authLoginButtonLabel => 'Entrar';

  @override
  String get authLoadingSigningIn => 'Entrando...';

  @override
  String get authWelcomeSkipButton => 'Explorar sem conta';

  @override
  String get authWelcomeQuestion => 'Está pronto para essa aventura?';

  @override
  String get authWelcomeSubtitle =>
      'Basta criar uma conta e começar a explorar o mundo dos Pokémon hoje!';

  @override
  String get authWelcomeCreateAccount => 'Criar conta';

  @override
  String get authWelcomeHaveAccount => 'Já tenho uma conta';

  @override
  String get authDefaultTrainerName => 'Treinador';

  @override
  String authLoginSuccessWelcomeBack(Object name) {
    return 'Bem-vindo de volta, $name!';
  }

  @override
  String get authLoginSuccessMessage =>
      'Esperamos que tenha tido uma longa jornada desde a última vez em que nos visitou.';

  @override
  String get authLoginSuccessContinue => 'Continuar';

  @override
  String get authLoginRequiredSemanticsLabel => 'Entre para salvar favoritos';

  @override
  String get authLoginRequiredTitle => 'Entre para salvar favoritos';

  @override
  String get authLoginRequiredDescription =>
      'Crie uma conta ou entre para sincronizar seus Pokémon favoritos.';

  @override
  String get authLoginRequiredSignIn => 'Entrar';

  @override
  String get authLoginRequiredCreateAccount => 'Criar conta';

  @override
  String get authLegalAcceptTerms =>
      'Aceite os Termos de uso e a Política de privacidade para continuar.';

  @override
  String get authSpamReminder =>
      'Se não encontrar, verifique também a pasta de spam ou lixo eletrônico.';

  @override
  String get authUnverifiedFirebase =>
      'E-mail ainda não verificado. Abra o link enviado e tente novamente. Se não encontrar, verifique também a pasta de spam ou lixo eletrônico.';

  @override
  String get authServiceUnavailable =>
      'Serviço indisponível. Tente novamente mais tarde.';

  @override
  String get authInvalidSession => 'Sessão inválida';

  @override
  String get authFillEmailAndPassword => 'Preencha e-mail e senha';

  @override
  String get authFillAllFields => 'Preencha todos os campos';

  @override
  String get authSignInToChangePassword => 'Faça login para alterar a senha';

  @override
  String get authSignInToContinue => 'Faça login para continuar';

  @override
  String get authLoginWithGoogleUnavailable => 'Login com Google indisponível';

  @override
  String get authGoogleSignInNeedsWasmWithoutIsolation =>
      'Login com Google exige Wasm sem isolamento cross-origin. Use --wasm --no-cross-origin-isolation (config Chrome Wasm).';

  @override
  String get authUseGoogleButton => 'Use o botão do Google para entrar';

  @override
  String get authLoginWithAppleUnavailable => 'Login com Apple indisponível';

  @override
  String get authLoginWithAppleOnlyOnIOS =>
      'Login com Apple disponível apenas no iOS';

  @override
  String get authInvalidCodeTryAgain => 'Código inválido. Tente novamente.';

  @override
  String get authPasswordsDoNotMatch => 'As senhas não coincidem';

  @override
  String get authEnterYourCurrentPassword => 'Informe sua senha atual';

  @override
  String get authEnterYourName => 'Informe seu nome';

  @override
  String authDisplayNameTooLong(int maxLength) {
    return 'Nome muito longo (máx. $maxLength caracteres).';
  }

  @override
  String get authCurrentPasswordIncorrect => 'Senha atual incorreta';

  @override
  String get authCreateAccountBeforeVerifying =>
      'Crie a conta antes de verificar o e-mail';

  @override
  String get authUseLinkToResetPassword =>
      'Use o link enviado por e-mail para redefinir a senha';

  @override
  String get authNewEmailDifferentFromCurrent =>
      'O novo e-mail deve ser diferente do atual';

  @override
  String get authForgotVerifyEmailTitle => 'Verifique seu e-mail';

  @override
  String authForgotVerifyEmailSent(Object email) {
    return 'Enviamos um link para redefinir sua senha em $email.';
  }

  @override
  String get authBackToLogin => 'Voltar ao login';

  @override
  String get authForgotSuccessTitle => 'Senha redefinida com sucesso!';

  @override
  String get authForgotSuccessSubtitle =>
      'Use sua nova senha para entrar na PokeData.';

  @override
  String get authRegisterWelcomeHeadline =>
      'Falta pouco para explorar esse mundo!';

  @override
  String get authRegisterSubtitle => 'Como deseja se conectar?';

  @override
  String get profileLogoutButton => 'Sair';

  @override
  String profileLoggedInAs(Object name) {
    return 'Você entrou como $name';
  }

  @override
  String get profileNotificationsTitle => 'Notificações';

  @override
  String get profileNotifyNewPokemon => 'Novos Pokémon';

  @override
  String get profileNotifyAppUpdates => 'Atualizações do app';

  @override
  String get profilePublicProfileLabel =>
      'Mostrar meu nome de treinador no ranking';

  @override
  String get profileLanguageTitle => 'Idioma';

  @override
  String get profileAppLanguageLabel => 'Idioma do app';

  @override
  String get profileGeneralTitle => 'Geral';

  @override
  String get profileVersionLabel => 'Versão';

  @override
  String get profileTermsLabel => 'Termos de uso';

  @override
  String get profilePrivacyLabel => 'Política de privacidade';

  @override
  String get profileAccountDeletionLabel => 'Exclusão de conta e dados';

  @override
  String get profileHelpLabel => 'Ajuda';

  @override
  String get profileAboutLabel => 'Sobre';

  @override
  String get profileSupportLabel => 'Apoiar o projeto';

  @override
  String get profileSupportError =>
      'Não foi possível abrir a página de doação. Tente de novo mais tarde.';

  @override
  String get profileRateAppLabel => 'Avaliar o app';

  @override
  String get profileRateAppError =>
      'Não foi possível abrir a loja. Tente de novo mais tarde.';

  @override
  String get appUpdateReadyMessage =>
      'Atualização baixada. Reinicie para instalar.';

  @override
  String get appUpdateRestartAction => 'Reiniciar';

  @override
  String get profileActionSuccess => 'Ação realizada com sucesso';

  @override
  String evolutionTriggerLevel(Object minLevel) {
    return 'Nível $minLevel';
  }

  @override
  String get evolutionTriggerTrade => 'Troca';

  @override
  String get evolutionTriggerUseItem => 'Usar item';

  @override
  String get evolutionTriggerLevelUp => 'Subir de nível';

  @override
  String get evolutionTriggerOther => 'Outro';

  @override
  String get evolutionTriggerDuringDay => 'Durante o dia';

  @override
  String get evolutionTriggerAtNight => 'À noite';

  @override
  String evolutionTriggerHoldingItem(Object heldItem) {
    return 'Segurando $heldItem';
  }

  @override
  String get statHp => 'HP';

  @override
  String get statAttack => 'Ataque';

  @override
  String get statDefense => 'Defesa';

  @override
  String get statSpecialAttack => 'Atq. Esp.';

  @override
  String get statSpecialDefense => 'Def. Esp.';

  @override
  String get statSpeed => 'Velocidade';

  @override
  String get abilityHiddenSuffix => ' (oculta)';

  @override
  String get genderNone => 'Sem gênero';

  @override
  String get genderMaleOnly => 'Somente macho';

  @override
  String get genderFemaleOnly => 'Somente fêmea';

  @override
  String genderFemalePercent(String percent) {
    return '$percent% fêmea';
  }

  @override
  String get hatchNever => 'Não choca de ovo';

  @override
  String hatchSteps(String steps) {
    return '$steps passos';
  }

  @override
  String get filterTypeLabel => 'Tipo';

  @override
  String get filterClearButton => 'Limpar';

  @override
  String get filterAllTypes => 'Todos os tipos';

  @override
  String get filterGenerationLabel => 'Geração';

  @override
  String get filterAdvancedLabel => 'Filtros avançados';

  @override
  String get filterTypesTitle => 'Tipos';

  @override
  String get filterTypeSemantics => 'Filtro de tipos de Pokémon';

  @override
  String get filterAdvancedTitle => 'Filtros avançados';

  @override
  String get filterWeaknessTitle => 'Fraqueza';

  @override
  String get filterHeightTitle => 'Altura';

  @override
  String get filterWeightTitle => 'Peso';

  @override
  String get filterFormsLabel => 'Formas';

  @override
  String get filterFormsTitle => 'Formas';

  @override
  String get filterFormsSemantics => 'Filtro de categorias de forma de Pokémon';

  @override
  String get filterFormMega => 'Mega';

  @override
  String get filterFormGigantamax => 'Gigantamax';

  @override
  String get filterFormRegional => 'Regionais';

  @override
  String get filterFormOtherSpecial => 'Outras especiais';

  @override
  String get filterShowShinyLabel => 'Mostrar shiny na lista';

  @override
  String get filterSortTitle => 'Ordem';

  @override
  String get filterSortSemantics => 'Ordenação da lista de Pokémon';

  @override
  String get filterNoPokemonFound => 'Nenhum Pokémon encontrado';

  @override
  String get recentPokemonTitle => 'Recentes';

  @override
  String get recentPokemonClear => 'Limpar';

  @override
  String recentPokemonOpenSemantics(String name) {
    return 'Abrir $name';
  }

  @override
  String get sortNumberAsc => 'Menor número';

  @override
  String get sortNumberDesc => 'Maior número';

  @override
  String get sortNameAsc => 'A-Z';

  @override
  String get sortNameDesc => 'Z-A';

  @override
  String get heightBucketSmall => 'Baixo (< 1 m)';

  @override
  String get heightBucketMedium => 'Médio (1–2 m)';

  @override
  String get heightBucketLarge => 'Alto (> 2 m)';

  @override
  String get weightBucketLight => 'Leve (< 10 kg)';

  @override
  String get weightBucketMedium => 'Médio (10–100 kg)';

  @override
  String get weightBucketHeavy => 'Pesado (> 100 kg)';

  @override
  String generationPicker(Object roman) {
    return 'Geração $roman';
  }

  @override
  String generationFallback(int id) {
    return 'Geração $id';
  }

  @override
  String regionGenerationBadgeEn(Object roman) {
    return 'GEN $roman';
  }

  @override
  String regionGenerationBadgePt(int number) {
    return '$numberª GERAÇÃO';
  }

  @override
  String get favoritesGuestTitle =>
      'Você precisa entrar em uma conta para fazer isso.';

  @override
  String get favoritesGuestSubtitle =>
      'Para acessar essa funcionalidade, é necessário fazer login ou criar uma conta. Faça isso agora!';

  @override
  String get favoritesGuestAction => 'Entre ou Cadastre-se';

  @override
  String get favoritesEmptyTitle => 'Você não favoritou nenhum Pokémon :(';

  @override
  String get favoritesEmptySubtitle =>
      'Clique no ícone de coração dos seus pokémons favoritos e eles aparecerão aqui.';

  @override
  String favoritesRemovedSnackbar(Object name) {
    return '$name removido dos favoritos';
  }

  @override
  String get pokemonDetailEvolutions => 'Evoluções';

  @override
  String get pokemonDetailNoEvolution => 'Este Pokémon não evolui.';

  @override
  String get pokemonDetailStats => 'Estatísticas';

  @override
  String get pokemonDetailWeaknesses => 'Fraquezas';

  @override
  String get detailWeight => 'Peso';

  @override
  String get detailHeight => 'Altura';

  @override
  String get detailCategory => 'Categoria';

  @override
  String get detailAbility => 'Habilidade';

  @override
  String get detailGender => 'Gênero';

  @override
  String get flavorTextTranslating => 'Traduzindo descrição...';

  @override
  String get favoriteAddSemantics => 'Adicionar aos favoritos';

  @override
  String get favoriteRemoveSemantics => 'Remover dos favoritos';

  @override
  String get authContinueWithApple => 'Continuar com a Apple';

  @override
  String get authContinueWithGoogle => 'Continuar com o Google';

  @override
  String get authContinueWithEmail => 'Continuar com um e-mail';

  @override
  String get legalAcceptPrefix => 'Li e aceito os ';

  @override
  String get legalAcceptMiddle => ' e a ';

  @override
  String get legalLoadTermsError =>
      'Não foi possível carregar os termos de uso.';

  @override
  String get legalLoadPrivacyError =>
      'Não foi possível carregar a política de privacidade.';

  @override
  String get legalLoadAccountDeletionError =>
      'Não foi possível carregar as informações de exclusão de conta.';

  @override
  String get helpFaqTitle => 'Perguntas frequentes';

  @override
  String get helpSupportTitle => 'Suporte';

  @override
  String get helpSupportBody =>
      'Não encontrou o que procura? Relate o problema pelo formulário abaixo para que nossa equipe possa investigar. Você pode anexar uma foto da galeria.';

  @override
  String get helpSupportBodyUnavailable =>
      'Não encontrou o que procura? Confira as perguntas frequentes acima. O relato de bugs não está disponível nesta build (Sentry sem configuração).';

  @override
  String get helpReportBugLabel => 'Reportar um bug no app';

  @override
  String get helpBugReportTitle => 'Reportar um bug';

  @override
  String get helpBugReportNameLabel => 'Nome';

  @override
  String get helpBugReportEmailLabel => 'E-mail';

  @override
  String get helpBugReportMessageLabel => 'Descrição';

  @override
  String get helpBugReportMessageHint =>
      'O que aconteceu? O que você esperava?';

  @override
  String get helpBugReportMessageRequired => 'Descreva o problema.';

  @override
  String get helpBugReportAttachmentLabel => 'Anexo (opcional)';

  @override
  String get helpBugReportAttachImage => 'Escolher imagem da galeria';

  @override
  String get helpBugReportRemoveImage => 'Remover imagem';

  @override
  String get helpBugReportSubmit => 'Enviar relato';

  @override
  String get helpBugReportSuccess => 'Obrigado! Seu relato foi enviado.';

  @override
  String get helpBugReportSubmitError =>
      'Não foi possível enviar o relato. Tente de novo.';

  @override
  String get helpBugReportPickImageError =>
      'Não foi possível abrir a galeria. Tente de novo.';

  @override
  String get helpExploreGuestQuestion => 'Como explorar sem criar conta?';

  @override
  String get helpExploreGuestAnswer =>
      'Na tela de boas-vindas, toque em \"Explorar sem conta\" para navegar pela Pokédex, regiões, detalhes dos Pokémon e jogar \"Quem é esse Pokémon?\" sem fazer login. Criar conta é opcional e libera favoritos sincronizados e o ranking online do jogo.';

  @override
  String get helpDiscoveryQuestion =>
      'Como funcionam o Pokémon do dia, Surpreenda-me e Recentes?';

  @override
  String get helpDiscoveryAnswer =>
      'No topo da aba PokeData, o card \"Pokémon do dia\" destaca um Pokémon diferente a cada dia. Toque em \"Surpreenda-me\" (ou \"Aleatório neste filtro\" quando houver filtros ativos) para abrir um Pokémon aleatório. Os Pokémon visitados aparecem na faixa \"Vistos recentemente\" para acesso rápido.';

  @override
  String get helpFavoriteQuestion => 'Como favoritar Pokémon?';

  @override
  String get helpFavoriteAnswer =>
      'Toque no ícone de coração na lista ou na tela de detalhes. Na aba Favoritos, você também pode deslizar um card para a esquerda para remover. É necessário entrar na conta para salvar e sincronizar favoritos entre dispositivos.';

  @override
  String get helpSoundQuestion => 'Como ouvir o som e a descrição do Pokémon?';

  @override
  String get helpSoundAnswer =>
      'Na tela de detalhes, toque no botão de som ou na imagem do Pokémon para ouvir o grito dele. Deslize a imagem para ver outras formas e toque no alto-falante da descrição para ouvi-la narrada.';

  @override
  String get helpFilterQuestion => 'Como filtrar a lista de Pokémon?';

  @override
  String get helpFilterAnswer =>
      'Na aba PokeData, use a barra de busca (nome ou número) e os filtros de Tipo, Formas (incluindo Shiny), Ordenação, Geração e Avançados (fraqueza, altura e peso). Cada região na aba Regiões também possui busca e filtros próprios.';

  @override
  String get helpMegaFormsQuestion =>
      'O que são mega evoluções e outras formas?';

  @override
  String get helpMegaFormsAnswer =>
      'Na aba PokeData, abra o filtro Formas e selecione categorias (Mega, Gigantamax, Regionais, Outras especiais ou Mostrar Shiny) para exibi-las na lista. Na tela de detalhes, você também pode deslizar a imagem do Pokémon para alternar entre essas formas e a versão Shiny.';

  @override
  String get helpGameQuestion =>
      'Como funciona o jogo \"Quem é esse Pokémon?\" e o ranking?';

  @override
  String get helpGameAnswer =>
      'Na aba Jogo, identifique cada Pokémon pela silhueta antes que o tempo acabe para acumular pontos. Com uma conta conectada, sua melhor pontuação pode ser publicada no ranking global; sem conta ou sem internet, você ainda pode jogar localmente.';

  @override
  String get helpUpdatesQuestion =>
      'Onde vejo as novidades e o histórico de versões?';

  @override
  String get helpUpdatesAnswer =>
      'Sempre que o app é atualizado, exibimos um resumo das novidades. Você também pode consultar o histórico completo de versões a qualquer momento tocando em \"Versão\" na aba Ajustes ou na tela Sobre.';

  @override
  String get helpOfflineQuestion => 'O app funciona offline?';

  @override
  String get helpOfflineAnswer =>
      'Pokémon e detalhes visitados recentemente continuam acessíveis pelo cache local, e o jogo \"Quem é esse Pokémon?\" também pode ser jogado offline. Para buscar novos Pokémon, atualizar dados ou enviar pontuações ao ranking global, é necessária conexão com a internet.';

  @override
  String aboutVersion(Object version, Object build) {
    return 'Versão $version ($build)';
  }

  @override
  String get aboutVersionLoading => 'Versão …';

  @override
  String get aboutVersionUnavailable => 'Versão indisponível';

  @override
  String get aboutTagline =>
      'Pokédex feita por fãs para explorar Pokémon, regiões, favoritos e detalhes — com dados da PokéAPI.';

  @override
  String get aboutDevelopedBy => 'Criado por';

  @override
  String get aboutAcknowledgments => 'Agradecimentos';

  @override
  String get aboutCredits => 'Créditos';

  @override
  String get aboutKaiqueTitle => 'Kaique Simão';

  @override
  String get aboutKaiqueBody => 'Criador do PokeData.';

  @override
  String get aboutJuniorTitle => 'Junior Saraiva';

  @override
  String get aboutJuniorBody => 'Criou o design visual que inspirou este app.';

  @override
  String get aboutLinkedInProfile => 'Perfil no LinkedIn';

  @override
  String get aboutFigmaProject => 'Ver o design original';

  @override
  String get aboutCreditPokeApiTitle => 'PokéAPI';

  @override
  String get aboutCreditPokeApiBody =>
      'Agradecemos pelos dados de Pokémon, espécies, tipos e evoluções usados neste app.';

  @override
  String get aboutSupportTitle => 'Apoiar o projeto';

  @override
  String get aboutSupportBody =>
      'O PokeData é gratuito para todo mundo — sem anúncios e nada fica travado. Se quiser ajudar a manter assim, uma contribuição opcional é sempre bem-vinda. E se não der pra doar agora, deixar uma avaliação na Play Store já ajuda demais!';

  @override
  String get aboutSupportBodyWeb =>
      'O PokeData é gratuito para todo mundo — sem anúncios e nada fica travado. Se quiser ajudar a manter assim, uma contribuição opcional é sempre bem-vinda. Sem pressão: apoiar não muda nada na sua experiência no app.';

  @override
  String get aboutSupportButton => 'Doar no Ko-fi';

  @override
  String get supportPromptTitle => 'Obrigado por apoiar o PokeData';

  @override
  String get supportPromptBody =>
      'Se puder, um café ajuda a manter o app no ar e sempre evoluindo. Não deu pra doar? Sem problemas — deixa pelo menos uma avaliação na Play Store, isso já ajuda demais!';

  @override
  String get supportPromptBodyWeb =>
      'Se puder, um café ajuda a manter o app no ar e sempre evoluindo.';

  @override
  String get supportPromptRateButton => 'Avaliar na Play Store';

  @override
  String get supportPromptNotNow => 'Agora não';

  @override
  String get androidWebInstallTitle => 'PokeData na Play Store';

  @override
  String get androidWebInstallBody =>
      'Você está usando a versão web em um Android. Instale o app pela Play Store para ter uma experiência mais rápida e completa!';

  @override
  String get androidWebInstallAction => 'Instalar na Play Store';

  @override
  String get androidWebInstallContinueWeb => 'Continuar na web';

  @override
  String get favoritesEmptySupportCta => 'Apoie com um café';

  @override
  String get aboutDisclaimer =>
      'O PokeData é um aplicativo de fãs, não oficial. Não é desenvolvido, endossado ou afiliado à Nintendo, Creatures Inc., GAME FREAK ou The Pokémon Company. Pokémon © Nintendo / Creatures Inc. / GAME FREAK.';

  @override
  String get errorNetworkOffline => 'Sem conexão com a internet.';

  @override
  String get errorTooManyRequests =>
      'Muitas requisições. Aguarde um momento e tente novamente.';

  @override
  String get errorServiceUnavailable =>
      'O serviço está temporariamente indisponível. Tente novamente em instantes.';

  @override
  String get errorGenericRetry => 'Algo deu errado. Tente novamente.';

  @override
  String errorLoadDataWithStatus(int statusCode) {
    return 'Não foi possível carregar os dados ($statusCode). Tente novamente.';
  }

  @override
  String get errorLoadPokemonList =>
      'Não foi possível carregar a lista de Pokémon';

  @override
  String get errorLoadPokemon => 'Não foi possível carregar o Pokémon';

  @override
  String get errorLoadRegions => 'Não foi possível carregar as regiões';

  @override
  String get errorLoadRegion => 'Não foi possível carregar a região';

  @override
  String get errorLoadPokedex => 'Não foi possível carregar a PokeData';

  @override
  String get errorLoadGeneration => 'Não foi possível carregar a geração';

  @override
  String get errorLoadType => 'Não foi possível carregar o tipo';

  @override
  String get errorLoadAbility => 'Não foi possível carregar a habilidade';

  @override
  String get errorLoadEggGroup => 'Não foi possível carregar o grupo de ovos';

  @override
  String get errorLoadItem => 'Não foi possível carregar o item';

  @override
  String get errorLoadEvolutionChain =>
      'Não foi possível carregar a cadeia evolutiva';

  @override
  String get errorLoadSpecies => 'Não foi possível carregar a espécie';

  @override
  String get errorLoadForm => 'Não foi possível carregar a forma';

  @override
  String get offlineEmptyCacheDefault =>
      'Sem conexão e nenhum Pokémon salvo no dispositivo.\nConecte-se uma vez para baixar a PokeData.';

  @override
  String get offlinePokemonNotCached =>
      'Este Pokémon não está salvo no dispositivo.';

  @override
  String offlineRegionPokedexNotCached(Object regionName) {
    return 'A PokeData da região de $regionName não está salva no dispositivo.\nAbra esta região online pelo menos uma vez.';
  }

  @override
  String authPasswordTooShort(int minLength) {
    return 'A senha deve ter pelo menos $minLength caracteres.';
  }

  @override
  String authPasswordTooLong(int maxLength) {
    return 'A senha deve ter no máximo $maxLength caracteres.';
  }

  @override
  String get authEmailAlreadyInUseSignIn =>
      'Este e-mail já está em uso. Use \"Já tenho uma conta\" para entrar.';

  @override
  String get authEmailAlreadyInUseTrySocial =>
      'Este e-mail já está em uso. Tente entrar com Google ou use \"Já tenho uma conta\".';

  @override
  String get authInvalidCredentialsGeneric =>
      'Credenciais inválidas. Tente novamente.';

  @override
  String get profileSocialAccountCredentials =>
      'Contas Google ou Apple não permitem alterar senha, e-mail ou nome por aqui.';

  @override
  String get profileLogoutConfirmSemantics => 'Confirmação de saída da conta';

  @override
  String get profileLogoutConfirmTitle => 'Tem certeza que deseja sair?';

  @override
  String get profileLogoutConfirmYes => 'Sim, Sair';

  @override
  String get profileLogoutConfirmYesSemantics => 'Sim, sair da conta';

  @override
  String get profileLogoutConfirmNo => 'Não, Cancelar';

  @override
  String get profileLogoutConfirmNoSemantics => 'Não, cancelar saída';

  @override
  String get profileDeleteAccountButton => 'Excluir conta';

  @override
  String get profileDeleteAccountConfirmSemantics =>
      'Confirmação de exclusão da conta';

  @override
  String get profileDeleteAccountConfirmTitle =>
      'Excluir sua conta permanentemente?';

  @override
  String get profileDeleteAccountConfirmBody =>
      'Isso remove sua conta e os favoritos sincronizados. Não é possível desfazer.';

  @override
  String get profileDeleteAccountConfirmYes => 'Sim, excluir conta';

  @override
  String get profileDeleteAccountConfirmYesSemantics =>
      'Sim, excluir conta permanentemente';

  @override
  String get profileDeleteAccountConfirmNo => 'Não, cancelar';

  @override
  String get profileDeleteAccountConfirmNoSemantics =>
      'Não, cancelar exclusão da conta';

  @override
  String get profileDeleteAccountPasswordHint => 'Senha atual';

  @override
  String get profileDeleteAccountError =>
      'Não foi possível excluir a conta. Tente de novo.';

  @override
  String get profileAccountDeletionLink => 'Como funciona a exclusão de conta';

  @override
  String get onboardingSlide1Title => 'Todos os Pokémon em um só Lugar';

  @override
  String get onboardingSlide1Subtitle =>
      'Acesse uma vasta lista de Pokémon de todas as gerações já feitas pela Nintendo';

  @override
  String get onboardingSlide2Title => 'Busque por tipo e região';

  @override
  String get onboardingSlide2Subtitle =>
      'Filtre Pokémon por tipo, geração e região para encontrar o que precisa em segundos.';

  @override
  String get onboardingSlide3Title => 'Mantenha sua PokeData atualizada';

  @override
  String get onboardingSlide3Subtitle =>
      'Cadastre-se e mantenha seu perfil, Pokémon favoritos, configurações e muito mais, salvos no aplicativo, mesmo sem conexão com a internet.';

  @override
  String get onboardingSkipButton => 'Pular';

  @override
  String get onboardingContinueButton => 'Continuar';

  @override
  String get onboardingStartButton => 'Vamos começar!';

  @override
  String get homeTutorialSkipButton => 'Pular';

  @override
  String get homeTutorialBackButton => 'Voltar';

  @override
  String get homeTutorialNextButton => 'Próximo';

  @override
  String get homeTutorialDoneButton => 'Entendi';

  @override
  String get homeTutorialReplayButton => 'Ver tutorial do app de novo';

  @override
  String homeTutorialStepLabel(int current, int total) {
    return 'Passo $current de $total';
  }

  @override
  String get homeTutorialSearchAndFiltersTitle => 'Buscar, filtrar e formas';

  @override
  String get homeTutorialSearchAndFiltersBody =>
      'Encontre qualquer Pokémon por nome ou número e filtre por tipo, geração, Mega, Gigantamax e Shiny.';

  @override
  String get homeTutorialDiscoveryTitle => 'Descoberta diária';

  @override
  String get homeTutorialDiscoveryBody =>
      'Conheça o Pokémon do dia ou toque em \"Surpreenda-me\" para explorar um Pokémon aleatório.';

  @override
  String get homeTutorialDetailCryTitle => 'Som e formas do Pokémon';

  @override
  String get homeTutorialDetailCryBody =>
      'Toque no botão de som ou no Pokémon para ouvir seu grito. Deslize a imagem para ver Shiny, Mega e outras formas.';

  @override
  String get homeTutorialDetailAudioAndInfoTitle =>
      'Descrição em áudio e detalhes';

  @override
  String get homeTutorialDetailAudioAndInfoBody =>
      'Toque no alto-falante para ouvir a descrição narrada. Role a tela para ver fraquezas, evoluções clicáveis e atributos.';

  @override
  String get homeTutorialRegionsTitle => 'Pokédex por região';

  @override
  String get homeTutorialRegionsBody =>
      'Explore cada região e geração separadamente, de Kanto a Paldea, com busca e filtros próprios.';

  @override
  String get homeTutorialGameTitle => 'Quem é esse Pokémon?';

  @override
  String get homeTutorialGameBody =>
      'Adivinhe silhuetas contra o tempo e dispute o ranking global.';

  @override
  String get homeTutorialFavoritesTitle => 'Favoritos';

  @override
  String get homeTutorialFavoritesBody =>
      'Toque no coração de qualquer Pokémon para salvar aqui e sincronizar entre dispositivos com uma conta.';

  @override
  String get homeTutorialSettingsTitle => 'Ajustes e novidades';

  @override
  String get homeTutorialSettingsBody =>
      'Alterne o idioma (PT/EN), gerencie sua conta, veja o histórico de versões e reveja este tutorial em Ajuda quando quiser.';

  @override
  String get profileCurrentPasswordLabel => 'Senha atual';

  @override
  String get profileSaveButton => 'Salvar';

  @override
  String get profileFinishButton => 'Concluir';

  @override
  String get profileBackToAccount => 'Voltar à conta';

  @override
  String get profileEditNameTitle => 'Editar nome';

  @override
  String get profileEditNameSubtitle =>
      'Este nome aparece no perfil e ao entrar na conta.';

  @override
  String get profileSecurityPasswordSubtitle =>
      'Por segurança, confirme sua senha antes de continuar.';

  @override
  String get changePasswordAppBarTitle => 'Trocar senha';

  @override
  String get changePasswordAppBarSuccess => 'Senha alterada';

  @override
  String get changePasswordHeadlineCurrent => 'Qual é sua senha atual?';

  @override
  String get changePasswordHeadlineConfirm => 'Confirme a nova senha';

  @override
  String get changePasswordSubtitleConfirm =>
      'Digite novamente a nova senha para confirmar.';

  @override
  String get changePasswordSaveButton => 'Salvar senha';

  @override
  String get changePasswordSuccessTitle => 'Senha alterada com sucesso!';

  @override
  String get changePasswordSuccessSubtitle =>
      'Sua nova senha já está ativa. Use-a no próximo login.';

  @override
  String get changeEmailAppBarTitle => 'Trocar e-mail';

  @override
  String get changeEmailAppBarSuccess => 'E-mail atualizado';

  @override
  String get changeEmailNewEmailLabel => 'Novo e-mail';

  @override
  String get changeEmailHeadlineCurrentPassword => 'Qual é sua senha atual?';

  @override
  String get changeEmailHeadlineNewEmail => 'Qual é o novo e-mail?';

  @override
  String get changeEmailHeadlineVerify => 'Confirme o novo e-mail';

  @override
  String get changeEmailSubtitleNewEmailFirebase =>
      'Enviaremos um link de verificação para o novo endereço.';

  @override
  String get changeEmailSubtitleNewEmailMock =>
      'Informe o novo e-mail da sua conta.';

  @override
  String changeEmailSubtitleVerifyFirebase(Object email) {
    return 'Abra o link enviado para $email e toque em \"Já confirmei\".';
  }

  @override
  String get changeEmailSendVerificationButton => 'Enviar verificação';

  @override
  String get changeEmailConfirmCodeButton => 'Confirmar código';

  @override
  String get changeEmailSuccessTitle => 'E-mail atualizado!';

  @override
  String changeEmailSuccessSubtitle(Object email) {
    return 'Sua conta agora usa $email.';
  }

  @override
  String get authRegisterSuccessTitle => 'Sua conta foi criada com Sucesso!';

  @override
  String get authRegisterSuccessSubtitle =>
      'Seja bem-vindo, treinador! Estamos animados para acompanhar sua jornada.';

  @override
  String get trainerAvatarBugCatcherLabel => 'Caçador de Insetos';

  @override
  String get trainerAvatarPokemaniacLabel => 'Pokémaníaco';

  @override
  String get pokemonImageLoadingSemantics => 'Carregando imagem do Pokémon';

  @override
  String get pokemonCryPlaySemantics => 'Reproduzir som do Pokémon';

  @override
  String get pokemonDescriptionTtsPlaySemantics => 'Ouvir descrição';

  @override
  String get pokemonDescriptionTtsStopSemantics => 'Parar leitura';

  @override
  String get pokemonFormLabelNormal => 'Normal';

  @override
  String get pokemonFormLabelShiny => 'Shiny';

  @override
  String get pokemonFormLabelMega => 'Mega';

  @override
  String get pokemonFormLabelMegaX => 'Mega X';

  @override
  String get pokemonFormLabelMegaY => 'Mega Y';

  @override
  String get pokemonFormLabelAlola => 'Alola';

  @override
  String get pokemonFormLabelGalar => 'Galar';

  @override
  String get pokemonFormLabelHisui => 'Hisui';

  @override
  String get pokemonFormLabelPaldea => 'Paldea';

  @override
  String get pokemonFormLabelGigantamax => 'Gigantamax';

  @override
  String pokemonFormCarouselSemantics(String formLabel) {
    return '$formLabel, deslize para ver outras formas';
  }

  @override
  String get pokemonFormsLoading => 'Carregando formas';

  @override
  String get firebaseConfigErrorTitle => 'Configuração indisponível';

  @override
  String get firebaseConfigErrorBody =>
      'Este build de produção requer Firebase. Configure dart_defines.json e reconstrua o app com --dart-define-from-file=dart_defines.json.';

  @override
  String get gameTitle => 'Quem é esse Pokémon?';

  @override
  String get gameGuestMessage => 'Jogar como convidado';

  @override
  String get gameStartButton => 'Começar partida';

  @override
  String get gameRoundPrompt => 'Qual Pokémon está escondido?';

  @override
  String get gameAnswerCorrect => 'Acertou!';

  @override
  String get gameAnswerWrong => 'Errou!';

  @override
  String get gameAnswerTimeout => 'Tempo esgotado!';

  @override
  String gameTimerSemantics(int seconds) {
    return 'Restam $seconds segundos';
  }

  @override
  String gameCorrectWas(String name) {
    return 'Era $name';
  }

  @override
  String gamePokemonNumber(Object id) {
    return 'Pokémon #$id';
  }

  @override
  String gameAnswerSemantics(Object name) {
    return 'Resposta $name';
  }

  @override
  String gameScore(Object score) {
    return '$score pontos';
  }

  @override
  String get gameResultTitle => 'Resultado da partida';

  @override
  String gameBestScore(Object score) {
    return 'Melhor pontuação: $score';
  }

  @override
  String get gamePlayAgainButton => 'Jogar novamente';

  @override
  String get gamePublishButton => 'Publicar pontuação';

  @override
  String get gameRetryPublicationButton => 'Tentar publicar novamente';

  @override
  String get gamePublicationPending => 'Publicando pontuação...';

  @override
  String get gamePublicationFailed => 'Não foi possível publicar a pontuação.';

  @override
  String get gamePublishedMessage => 'Pontuação publicada no ranking.';

  @override
  String get gamePublicOnlyMessage =>
      'Entre na sua conta para publicar sua pontuação no ranking.';

  @override
  String get gameAbandonTooltip => 'Abandonar partida';

  @override
  String get gameAbandonTitle => 'Sair da partida?';

  @override
  String get gameAbandonMessage => 'Seu progresso nesta partida será perdido.';

  @override
  String get gameAbandonButton => 'Sair da partida';

  @override
  String get gameKeepPlayingButton => 'Continuar jogando';

  @override
  String get gameLoading => 'Preparando partida...';

  @override
  String get gameError => 'Não foi possível iniciar a partida.';

  @override
  String get gameOnlineStartError =>
      'Não foi possível conectar ao ranking. Tente novamente ou jogue offline (sem ranking).';

  @override
  String get gamePlayOfflineButton => 'Jogar offline (sem ranking)';

  @override
  String get gameOfflineNotRankedMessage =>
      'Partida offline: esta pontuação não entra no ranking.';

  @override
  String get gameAnswerError => 'Não foi possível enviar sua resposta.';

  @override
  String get gameRetryButton => 'Tentar novamente';

  @override
  String get gameLeaderboardButton => 'Ver ranking';

  @override
  String get leaderboardTitle => 'Ranking';

  @override
  String get leaderboardGeneralTab => 'Geral';

  @override
  String get leaderboardWeeklyTab => 'Esta semana';

  @override
  String get leaderboardDailyStreakTab => 'Sequência';

  @override
  String leaderboardStreakDays(int count) {
    return '${count}d';
  }

  @override
  String leaderboardBestStreakSubtitle(int count) {
    return 'Recorde: ${count}d';
  }

  @override
  String get leaderboardCurrentUser => 'Você';

  @override
  String get leaderboardAnonymousTrainer => 'Treinador anônimo';

  @override
  String get leaderboardEmpty => 'Nenhuma pontuação foi publicada ainda.';

  @override
  String get leaderboardOffline => 'O ranking está indisponível offline.';

  @override
  String get leaderboardError => 'Não foi possível carregar o ranking.';

  @override
  String get leaderboardRetry => 'Tentar novamente';

  @override
  String get leaderboardSignInGuidance =>
      'Entre para publicar sua pontuação e aparecer com seu nome de treinador.';

  @override
  String get dailyChallengeTitle => 'Desafio diário';

  @override
  String get dailyChallengeSubtitle => 'Um Pokémon por dia para todos';

  @override
  String get dailyChallengePlayButton => 'Jogar desafio diário';

  @override
  String get dailyChallengePlayedBadge => 'Concluído hoje';

  @override
  String get dailyChallengeWinBadge => 'Acertou!';

  @override
  String get dailyChallengeLossBadge => 'Não foi hoje';

  @override
  String dailyChallengeStreakShort(int count) {
    return '${count}d';
  }

  @override
  String dailyChallengeBestStreak(int count) {
    return 'Recorde: ${count}d';
  }

  @override
  String dailyChallengeNextIn(String time) {
    return 'Próximo em $time';
  }

  @override
  String get dailyChallengeDoneButton => 'Concluir';

  @override
  String get dailyChallengeShareButton => 'Compartilhar resultado';

  @override
  String get dailyChallengeShareCopied => 'Resultado copiado!';

  @override
  String dailyChallengeShareWin(String date, int streak, String url) {
    return 'PokeData Desafio Diário ($date) · Acertei! ✅ · 🔥 ${streak}d de sequência\n$url';
  }

  @override
  String dailyChallengeShareLoss(String date, String url) {
    return 'PokeData Desafio Diário ($date) · Não foi dessa vez ❌\n$url';
  }

  @override
  String dailyChallengeViewEntryButton(String name) {
    return 'Ver ficha de $name';
  }

  @override
  String get dailyChallengeViewLeaderboardButton => 'Ver ranking de sequência';

  @override
  String get dailyChallengeSignInHint =>
      'Entre para sincronizar sua sequência e entrar no ranking.';

  @override
  String get dailyChallengeLoadError =>
      'Não foi possível carregar o desafio de hoje.';

  @override
  String get dailyChallengeSubmitError =>
      'Não foi possível enviar sua resposta.';

  @override
  String dailyChallengeCurrentStreakResult(int count) {
    return 'Sequência atual: ${count}d';
  }

  @override
  String dailyChallengeTotalWins(int count) {
    return 'Vitórias totais: $count';
  }

  @override
  String get whatsNewTitle => 'O que há de novo';

  @override
  String whatsNewVersionLabel(String version) {
    return 'Versão $version';
  }

  @override
  String get whatsNewDismissButton => 'Entendi';

  @override
  String get whatsNewRateButton => 'Avaliar o app';

  @override
  String get whatsNewPlayButton => 'Jogar';

  @override
  String get whatsNewDonateButton => 'Doar';

  @override
  String get whatsNewSheetSemantics => 'Novidades desta versão';

  @override
  String get whatsNewDismissSemantics => 'Fechar novidades';

  @override
  String get whatsNewRateSemantics => 'Avaliar o app na loja';

  @override
  String get whatsNewPlaySemantics => 'Abrir o jogo de adivinhar';

  @override
  String get whatsNewDonateSemantics =>
      'Apoiar o PokeData com uma doação voluntária';

  @override
  String get whatsNewHistoryTitle => 'Histórico de versões';

  @override
  String get whatsNewLatestBadge => 'Atual';

  @override
  String get whatsNewCloseButton => 'Fechar';

  @override
  String get whatsNewEmptyFallback => 'Nenhum histórico de versões disponível.';

  @override
  String get profileAccountTitle => 'Minha conta';

  @override
  String get profileAccountManageHint => 'Gerenciar dados, senha e saída';

  @override
  String get profileVersionSemantics =>
      'Ver histórico de versões do aplicativo';

  @override
  String get pokemonOfTheDayBadge => 'Pokémon do dia';

  @override
  String get surpriseMeButton => 'Surpreenda-me';

  @override
  String pokemonOfTheDayOpenSemantics(String name) {
    return 'Abrir Pokémon do dia, $name';
  }

  @override
  String get surpriseMeSemantics => 'Abrir um Pokémon aleatório';

  @override
  String get surpriseMeFilteredButton => 'Aleatório neste filtro';

  @override
  String get surpriseMeFilteredSemantics =>
      'Abrir um Pokémon aleatório dos filtros ativos';

  @override
  String get pokemonShareButtonSemantics => 'Compartilhar Pokémon';

  @override
  String get pokemonShareSheetTitle => 'Compartilhar Pokémon';

  @override
  String get pokemonShareCardAction => 'Compartilhar card';

  @override
  String get pokemonShareLinkAction => 'Compartilhar link';

  @override
  String get pokemonShareDownloadAction => 'Baixar card (PNG)';

  @override
  String get pokemonShareCardDownloaded => 'Card baixado!';

  @override
  String get pokemonShareCopyLinkAction => 'Copiar link';

  @override
  String get pokemonShareLinkCopied => 'Link copiado!';

  @override
  String get pokemonShareError =>
      'Não foi possível compartilhar agora. Tente novamente.';

  @override
  String pokemonShareMessage(String name, String number, String url) {
    return 'Confira $name ($number) no PokeData! $url';
  }

  @override
  String get pokemonShareStatHp => 'HP';

  @override
  String get pokemonShareStatAtk => 'ATK';

  @override
  String get pokemonShareStatDef => 'DEF';

  @override
  String get pokemonShareStatSpAtk => 'SpA';

  @override
  String get pokemonShareStatSpDef => 'SpD';

  @override
  String get pokemonShareStatSpeed => 'Spe';

  @override
  String get pokemonShareStatTotal => 'Total';

  @override
  String get pokemonShareBranding => 'PokeData · pokedata.kaique.site';

  @override
  String get webInstallBannerAndroidTitle => 'PokeData no Google Play';

  @override
  String get webInstallBannerAndroidSubtitle =>
      'Instale o app oficial para acesso rápido e experiência completa.';

  @override
  String get webInstallBannerAndroidCta => 'Instalar';

  @override
  String get webInstallBannerIosTitle => 'Adicione o PokeData à Tela de Início';

  @override
  String get webInstallBannerIosSubtitle =>
      'Abra como app direto da sua tela inicial no iPhone ou iPad.';

  @override
  String get webInstallBannerIosCta => 'Como instalar';

  @override
  String get webInstallBannerDismissSemantics =>
      'Dispensar aviso de instalação';

  @override
  String get iosPwaInstallSheetTitle => 'Instalar no iPhone ou iPad';

  @override
  String get iosPwaInstallSheetSubtitle =>
      'Siga estes passos no Safari (ou no menu Compartilhar do navegador) para adicionar o PokeData à Tela de Início.';

  @override
  String get iosPwaInstallStep1 =>
      'Toque no botão Compartilhar na barra do Safari ou do navegador.';

  @override
  String get iosPwaInstallStep2 =>
      'Role a lista e toque em \"Adicionar à Tela de Início\".';

  @override
  String get iosPwaInstallStep3 =>
      'Toque em \"Adicionar\" no canto superior direito.';

  @override
  String get iosPwaInstallDoneButton => 'Entendi';

  @override
  String get notificationsDailyGameLabel => 'Desafio diário e sequência';

  @override
  String get notificationsDailyGameSubtitle =>
      'Lembrete diário quando você ainda não jogou hoje.';

  @override
  String get notificationsDiscoveryLabel => 'Descoberta e novidades';

  @override
  String get notificationsDiscoverySubtitle =>
      'Convites ocasionais para explorar a Pokédex, regiões e favoritos.';

  @override
  String get notificationsSupportLabel => 'Apoio e avaliação';

  @override
  String get notificationsSupportSubtitle =>
      'Lembretes raros para apoiar o projeto ou avaliar o app.';

  @override
  String notificationsQuietHoursNote(
    String startHour,
    String endHour,
    int cap,
  ) {
    return 'Horário silencioso: ${startHour}h–${endHour}h · máx. $cap/semana';
  }

  @override
  String notificationsQuietHoursSplitNote(
    String startHour,
    String endHour,
    int cap,
  ) {
    return 'Horário silencioso: ${startHour}h–${endHour}h · 1/dia no desafio + até $cap/semana em outras dicas';
  }

  @override
  String get notificationsDailyReminderTimeLabel =>
      'Horário do lembrete diário';

  @override
  String get notificationsOpenSettingsButton => 'Abrir configurações';

  @override
  String get notificationsDailyOptInTitle => 'Não perca sua sequência!';

  @override
  String get notificationsDailyOptInBody =>
      'Quer receber um lembrete diário para não esquecer o desafio \"Quem é esse Pokémon?\"?';

  @override
  String get notificationsDailyOptInEnable => 'Ativar lembretes';

  @override
  String get notificationsDailyOptInLater => 'Agora não';

  @override
  String get notificationsWebUnsupportedMessage =>
      'Notificações agendadas não estão disponíveis no navegador. Use o app Android para recebê-las.';

  @override
  String get notificationsPermissionDeniedMessage =>
      'Permissão de notificações desativada no sistema. Ative nas configurações do aparelho para receber lembretes.';

  @override
  String get notificationsChannelDailyGameName => 'Desafio diário';

  @override
  String get notificationsChannelDailyGameDesc =>
      'Lembretes do desafio diário e sequência de jogos.';

  @override
  String get notificationsChannelDiscoveryName => 'Descoberta e novidades';

  @override
  String get notificationsChannelDiscoveryDesc =>
      'Dicas ocasionais para explorar a Pokédex e regiões.';

  @override
  String get notificationsChannelSupportName => 'Apoio e avaliação';

  @override
  String get notificationsChannelSupportDesc =>
      'Lembretes ocasionais para apoiar ou avaliar o PokeData.';

  @override
  String get notificationsDailyGameTitle => 'Quem é esse Pokémon hoje?';

  @override
  String get notificationsDailyGameBody =>
      'Seu desafio diário está pronto! Jogue agora para manter sua sequência.';

  @override
  String get notificationsReengagementTitle =>
      'Novas descobertas esperam por você';

  @override
  String get notificationsReengagementBody =>
      'Volte ao PokeData para explorar Pokémon, evoluções e regiões.';

  @override
  String get notificationsDiscoveryTitle => 'Explore algo novo no PokeData';

  @override
  String get notificationsDiscoveryBody =>
      'Que tal descobrir um Pokémon diferente ou revisitar uma região?';

  @override
  String get notificationsSupportTitle => 'Curte o PokeData?';

  @override
  String get notificationsSupportBody =>
      'O app é grátis e sem anúncios. Se quiser apoiar o projeto, passe na página Sobre.';

  @override
  String get notificationsReviewTitle => 'Avalie o PokeData';

  @override
  String get notificationsReviewBody =>
      'Sua avaliação ajuda mais treinadores a encontrarem o app!';

  @override
  String get pokemonDetailTypeEffectiveness => 'Efetividade de tipos';

  @override
  String get pokemonDetailEffectivenessQuadWeak => 'Muito fraco';

  @override
  String get pokemonDetailEffectivenessDoubleWeak => 'Fraco';

  @override
  String get pokemonDetailEffectivenessHalfResist => 'Resistente';

  @override
  String get pokemonDetailEffectivenessQuarterResist => 'Muito resistente';

  @override
  String get pokemonDetailEffectivenessImmune => 'Imune';

  @override
  String get pokemonStatsTotal => 'Total';

  @override
  String get pokemonStatsViewBars => 'Barras';

  @override
  String get pokemonStatsViewRadar => 'Radar';

  @override
  String get pokemonStatsLevelBase => 'Base';

  @override
  String get pokemonStatsLevel50 => 'Nív. 50';

  @override
  String get pokemonStatsLevel100 => 'Nív. 100';

  @override
  String get pokemonStatsAssumptions =>
      'Mín.: 0 IV, 0 EV · Máx.: 31 IV, 252 EV · Natureza neutra';

  @override
  String get evolutionTriggerFriendship => 'Amizade';

  @override
  String get evolutionTriggerAffection => 'Afeto';

  @override
  String evolutionTriggerBeauty(Object value) {
    return 'Beleza $value+';
  }

  @override
  String evolutionTriggerKnowsMove(Object move) {
    return 'Sabe $move';
  }

  @override
  String evolutionTriggerKnowsMoveType(Object type) {
    return 'Sabe golpe $type';
  }

  @override
  String evolutionTriggerTradeFor(Object species) {
    return 'Trocar por $species';
  }

  @override
  String evolutionTriggerNearLocation(Object location) {
    return 'Perto de $location';
  }

  @override
  String get evolutionTriggerRain => 'Chuva';

  @override
  String get evolutionTriggerTurnUpsideDown =>
      'Vire o aparelho de cabeça para baixo';

  @override
  String get evolutionTriggerFemale => 'Fêmea';

  @override
  String get evolutionTriggerMale => 'Macho';

  @override
  String get evolutionTriggerAtkGtDef => 'Atq > Def';

  @override
  String get evolutionTriggerAtkEqDef => 'Atq = Def';

  @override
  String get evolutionTriggerAtkLtDef => 'Atq < Def';

  @override
  String evolutionTriggerPartySpecies(Object species) {
    return 'Com $species na equipe';
  }

  @override
  String evolutionTriggerPartyType(Object type) {
    return 'Com tipo $type na equipe';
  }

  @override
  String get evolutionTriggerAtDusk => 'Ao entardecer';

  @override
  String get movesetTitle => 'Golpes';

  @override
  String get movesetFilterAll => 'Todos';

  @override
  String get movesetFilterLevel => 'Nível';

  @override
  String get movesetFilterMachine => 'TM/HM';

  @override
  String get movesetFilterEgg => 'Ovo';

  @override
  String get movesetFilterTutor => 'Tutor';

  @override
  String get movesetFilterOther => 'Outro';

  @override
  String get movesetBadgeLevelPrefix => 'Nv.';

  @override
  String get movesetBadgeMachine => 'TM';

  @override
  String get movesetBadgeEgg => 'Ovo';

  @override
  String get movesetBadgeTutor => 'Tutor';

  @override
  String get movesetBadgeOther => 'Outro';

  @override
  String get movesetStatPower => 'Pod';

  @override
  String get movesetStatAccuracy => 'Prec';

  @override
  String get movesetStatPp => 'PP';

  @override
  String get movesetDamagePhysical => 'Físico';

  @override
  String get movesetDamageSpecial => 'Especial';

  @override
  String get movesetDamageStatus => 'Status';

  @override
  String movesetShowAll(int count) {
    return 'Ver todos os $count golpes';
  }

  @override
  String get movesetShowLess => 'Ver menos';

  @override
  String get abilityEffectTitle => 'Efeito';

  @override
  String get abilityHiddenBadge => 'Oculta';

  @override
  String abilityPokemonCount(int count) {
    return '$count Pokémon';
  }

  @override
  String get abilityLoadMore => 'Carregar mais';

  @override
  String get abilityEmptyPokemonList =>
      'Nenhum Pokémon encontrado para esta habilidade.';

  @override
  String get abilityShowMore => 'Mostrar mais';

  @override
  String get abilityShowLess => 'Mostrar menos';

  @override
  String get errorLoadMove => 'Não foi possível carregar os detalhes do golpe.';

  @override
  String get filterEggGroupTitle => 'Grupo de ovo';

  @override
  String get filterAbilityTitle => 'Habilidade';

  @override
  String get filterAbilitySearchHint => 'Buscar habilidade...';

  @override
  String get filterAbilityEmpty => 'Nenhuma habilidade encontrada';

  @override
  String get filterAbilityAny => 'Qualquer habilidade';

  @override
  String get filterSpecialCategoryTitle => 'Categoria';

  @override
  String get filterCategoryLegendary => 'Lendário';

  @override
  String get filterCategoryMythical => 'Mítico';

  @override
  String get filterCategoryUltraBeast => 'Ultra Criatura';

  @override
  String get sortBstDesc => 'Maior BST';

  @override
  String get sortBstAsc => 'Menor BST';

  @override
  String get sortHpDesc => 'Maior HP';

  @override
  String get sortAttackDesc => 'Maior Ataque';

  @override
  String get sortDefenseDesc => 'Maior Defesa';

  @override
  String get sortSpAtkDesc => 'Maior Atq. Esp.';

  @override
  String get sortSpDefDesc => 'Maior Def. Esp.';

  @override
  String get sortSpeedDesc => 'Maior Velocidade';

  @override
  String get filterTypesUpToTwoHint => 'Selecione até 2 tipos';

  @override
  String get offlinePackTitle => 'Pokédex offline';

  @override
  String get offlinePackStatusReady => 'Pronto offline';

  @override
  String get offlinePackStatusPaused => 'Pausado';

  @override
  String get offlinePackStatusDownloading => 'Baixando…';

  @override
  String get offlinePackStatusError => 'Erro';

  @override
  String offlinePackCoverage(int cached, int total, int percent) {
    return '$cached / $total · $percent%';
  }

  @override
  String get offlinePackIncludeDetailsLabel =>
      'Baixar também detalhes completos (mais lento)';

  @override
  String get offlinePackDownloadLabel => 'Baixar';

  @override
  String get offlinePackResumeLabel => 'Continuar';

  @override
  String get offlinePackPauseLabel => 'Pausar';

  @override
  String get offlinePackRetryLabel => 'Tentar novamente';

  @override
  String get offlinePackClearLabel => 'Limpar pacote';

  @override
  String get offlinePackBannerPrompt => 'Baixe a Pokédex para usar offline';

  @override
  String offlinePackBannerDownloading(int percent) {
    return 'Baixando pacote offline… $percent%';
  }

  @override
  String get offlinePackBannerDismissSemantics =>
      'Dispensar aviso de download offline';

  @override
  String get referenceDexMovesTitle => 'Golpes';

  @override
  String get referenceDexItemsTitle => 'Itens';

  @override
  String get referenceDexAbilitiesTitle => 'Habilidades';

  @override
  String get referenceDexSearchMovesHint => 'Buscar golpes...';

  @override
  String get referenceDexSearchItemsHint => 'Buscar itens...';

  @override
  String get referenceDexSearchAbilitiesHint => 'Buscar habilidades...';

  @override
  String get referenceDexEmptySearchMessage =>
      'Nenhum resultado corresponde à busca.';

  @override
  String get referenceDexEmptyListMessage => 'Nenhum registro encontrado.';

  @override
  String get referenceDexEffectTitle => 'Efeito';

  @override
  String get referenceDexPowerLabel => 'Poder';

  @override
  String get referenceDexAccuracyLabel => 'Precisão';

  @override
  String get referenceDexPpLabel => 'PP';

  @override
  String get referenceDexPriorityLabel => 'Prioridade';

  @override
  String get referenceDexPhysicalLabel => 'Físico';

  @override
  String get referenceDexSpecialLabel => 'Especial';

  @override
  String get referenceDexStatusLabel => 'Status';

  @override
  String get referenceDexLearnedByTitle => 'Aprendido por';

  @override
  String get referenceDexHeldByTitle => 'Segurado por';

  @override
  String get referenceDexCostLabel => 'Custo';

  @override
  String get referenceDexCategoryLabel => 'Categoria';

  @override
  String get referenceDexFreeLabel => 'Grátis';

  @override
  String get referenceDexNoPokemonMessage => 'Nenhum Pokémon encontrado.';

  @override
  String get referenceDexShowMoreLabel => 'Ver mais';

  @override
  String get referenceDexShowLessLabel => 'Ver menos';

  @override
  String get eggGroupMonster => 'Monstro';

  @override
  String get eggGroupWater1 => 'Água 1';

  @override
  String get eggGroupBug => 'Inseto';

  @override
  String get eggGroupFlying => 'Voador';

  @override
  String get eggGroupGround => 'Campo';

  @override
  String get eggGroupFairy => 'Fada';

  @override
  String get eggGroupPlant => 'Planta';

  @override
  String get eggGroupHumanshape => 'Humanoide';

  @override
  String get eggGroupWater3 => 'Água 3';

  @override
  String get eggGroupMineral => 'Mineral';

  @override
  String get eggGroupIndeterminate => 'Amorfo';

  @override
  String get eggGroupWater2 => 'Água 2';

  @override
  String get eggGroupDitto => 'Ditto';

  @override
  String get eggGroupDragon => 'Dragão';

  @override
  String get eggGroupNoEggs => 'Sem ovo';

  @override
  String get pokemonStatsLevelMode => 'Por nível';

  @override
  String get pokemonStatsLevelPrefix => 'Nív.';

  @override
  String get pokemonStatsAssumptionsTitle => 'Parâmetros do cálculo';

  @override
  String get pokemonStatsAssumptionsMin => 'Mín.: 0 IV · 0 EV';

  @override
  String get pokemonStatsAssumptionsMax => 'Máx.: 31 IV · 252 EV';

  @override
  String get pokemonStatsAssumptionsNature => 'Natureza neutra (1,0×)';

  @override
  String get movesetSearchHint => 'Buscar golpe...';

  @override
  String get movesetSearchEmpty => 'Nenhum golpe encontrado para a busca.';

  @override
  String get movesetSortByLevel => 'Nível · A–Z';

  @override
  String get movesetSortAlpha => 'A–Z';

  @override
  String get detailAbilitiesTitle => 'Habilidades';

  @override
  String get searchScopeTitle => 'Buscar por...';

  @override
  String get searchScopePokemon => 'Pokémon';

  @override
  String get searchScopePokemonSubtitle =>
      'Busque por nome ou número na Pokédex';

  @override
  String get searchScopeMovesSubtitle => 'Poder, precisão, tipo e quem aprende';

  @override
  String get searchScopeItemsSubtitle => 'Efeito, custo e Pokémon que seguram';

  @override
  String get searchScopeAbilitiesSubtitle =>
      'Efeito e Pokémon com cada habilidade';

  @override
  String get filterSortPrefix => 'Ordenar:';

  @override
  String get filterCategoryChipLabel => 'Categoria';

  @override
  String get notificationsOptInTitle => 'Ativar notificações?';

  @override
  String get notificationsOptInBody =>
      'Receba lembretes do desafio diário, destaques da Pokédex e novidades do app. Sem spam.';

  @override
  String get notificationsOptInEnable => 'Ativar notificações';

  @override
  String get notificationsOptInLater => 'Agora não';

  @override
  String get filterMoveTitle => 'Golpe';

  @override
  String get filterMoveSearchHint => 'Buscar golpe...';

  @override
  String get filterMoveEmpty => 'Nenhum golpe encontrado';

  @override
  String get filterMoveAny => 'Qualquer golpe';

  @override
  String get filterItemTitle => 'Item';

  @override
  String get filterItemSearchHint => 'Buscar item...';

  @override
  String get filterItemEmpty => 'Nenhum item encontrado';

  @override
  String get filterItemAny => 'Qualquer item';

  @override
  String get movesetFilterZMove => 'Z-Move';

  @override
  String get movesetFilterGMax => 'G-Max';

  @override
  String get movesetBadgeZMove => 'Z-Move';

  @override
  String get movesetBadgeGMax => 'G-Max';

  @override
  String get movesDexCategoryAll => 'Todos';

  @override
  String get movesDexCategoryZMoves => 'Z-Moves';

  @override
  String get movesDexCategoryGMax => 'G-Max';

  @override
  String get movesDexCategoryMax => 'Max';
}
