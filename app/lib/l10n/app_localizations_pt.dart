// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Siegel';

  @override
  String get continueButton => 'Continuar';

  @override
  String get welcomeTitle => 'Boas-vindas ao Siegel';

  @override
  String get historyNotice =>
      'Suas mensagens ficam salvas só neste celular. Se você perder, redefinir o aparelho ou apagar o app, seu histórico de conversas some para sempre. Não há backups.';

  @override
  String get phoneTitle => 'Seu número de telefone';

  @override
  String get phoneHint => '+55 11 90000 0000';

  @override
  String ageConfirm(int age) {
    return 'Tenho pelo menos $age anos';
  }

  @override
  String get sendCode => 'Enviar código';

  @override
  String codeTitle(String phone) {
    return 'Digite o código de 6 dígitos enviado para $phone';
  }

  @override
  String get codeLabel => 'Código';

  @override
  String get verify => 'Verificar';

  @override
  String get pinTitle => 'Bloqueio de registro';

  @override
  String get pinHelp =>
      'Este número está protegido por um PIN. Digite-o para continuar.';

  @override
  String get pinLabel => 'PIN de 4 dígitos';

  @override
  String get profileTitle => 'Seu perfil';

  @override
  String get usernameLabel => '@usuário';

  @override
  String get usernameHelp =>
      'De 4 a 32 caracteres: a–z, 0–9, _ e . Começa com uma letra. É assim que as pessoas encontram você.';

  @override
  String get displayNameLabel => 'Nome de exibição';

  @override
  String get save => 'Salvar';

  @override
  String get lockOfferTitle => 'Proteja sua conta com um PIN';

  @override
  String get lockOfferBody =>
      'Se alguém tomar seu número de telefone, também vai precisar deste PIN para registrá-lo. Não o esqueça.';

  @override
  String get setPin => 'Criar PIN';

  @override
  String get skip => 'Pular';

  @override
  String get skipWarningTitle => 'Pular o PIN?';

  @override
  String get skipWarningBody =>
      'Sem um PIN, qualquer pessoa que assumir seu número de telefone (por exemplo, clonando seu chip) pode tomar sua conta e seu @usuário.';

  @override
  String get skipAnyway => 'Pular mesmo assim';

  @override
  String get cancel => 'Cancelar';

  @override
  String homeRegistered(String username) {
    return 'Você é @$username';
  }

  @override
  String get settings => 'Configurações';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteConfirmTitle => 'Excluir sua conta?';

  @override
  String get deleteConfirmBody =>
      'Sua conta, seu @usuário e todos os dados no nosso servidor são excluídos, e este celular é apagado. Não dá para desfazer.';

  @override
  String get delete => 'Excluir';

  @override
  String get errPhoneInvalid => 'Esse número de telefone não parece válido.';

  @override
  String get errRateLimited =>
      'Tentativas demais. Aguarde e tente de novo mais tarde.';

  @override
  String get errOtpInvalid => 'Código errado ou expirado.';

  @override
  String get errLockInvalid => 'PIN errado.';

  @override
  String get errLockLocked =>
      'PIN errado vezes demais. Tente de novo em 24 horas.';

  @override
  String get errUsernameInvalid => 'Esse nome de usuário não é permitido.';

  @override
  String get errUsernameTaken => 'Esse nome de usuário já está em uso.';

  @override
  String get errUsernameTooSoon =>
      'Você pode mudar seu nome de usuário uma vez a cada 30 dias.';

  @override
  String get errPinInvalid => 'O PIN deve ter exatamente 4 dígitos.';

  @override
  String get errDisplayNameInvalid => 'Digite um nome de 1 a 64 caracteres.';

  @override
  String get errNetwork =>
      'Não foi possível acessar o servidor. Verifique sua conexão.';

  @override
  String get errGeneric => 'Algo deu errado. Tente de novo.';

  @override
  String get appLock => 'Bloqueio do app';

  @override
  String get appLockSubtitle =>
      'Pedir sua digital, seu rosto ou a senha do celular para abrir o Siegel.';

  @override
  String get lockAfter => 'Bloquear após';

  @override
  String get lockImmediately => 'Imediatamente';

  @override
  String lockMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String lockHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String get screenSecurity => 'Segurança de tela';

  @override
  String get screenSecuritySubtitle =>
      'Bloquear capturas e gravações de tela do Siegel.';

  @override
  String get lockedTitle => 'O Siegel está bloqueado';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get unlockReason => 'Desbloquear o Siegel';

  @override
  String get errNoDeviceLock =>
      'Não foi possível confirmar que é você. Configure primeiro um bloqueio de tela no celular.';

  @override
  String get appLogo => 'Logotipo do Siegel';

  @override
  String get chatsTitle => 'Conversas';

  @override
  String get newChat => 'Nova conversa';

  @override
  String get noChats =>
      'Nenhuma conversa ainda. Comece uma com o @usuário de alguém.';

  @override
  String get newContact => 'Novo contato';

  @override
  String get messageHint => 'Mensagem';

  @override
  String get send => 'Enviar';

  @override
  String get startChat => 'Iniciar conversa';

  @override
  String get errUsernameNotFound => 'Ninguém tem esse nome de usuário.';

  @override
  String get errNoKeyPackages =>
      'Essa conta não pode receber mensagens agora. Tente mais tarde.';

  @override
  String get errTextInvalid => 'As mensagens podem ter até 64 KB de texto.';

  @override
  String get messageRequests => 'Pedidos de mensagem';

  @override
  String messageRequestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pedidos de mensagem',
      one: '1 pedido de mensagem',
    );
    return '$_temp0';
  }

  @override
  String get noRequests => 'Nenhum pedido de mensagem.';

  @override
  String requestBanner(String name) {
    return '$name quer conversar com você. A pessoa não verá seu nome nem saberá que você leu isto até você aceitar.';
  }

  @override
  String get accept => 'Aceitar';

  @override
  String get block => 'Bloquear';

  @override
  String blockConfirmTitle(String name) {
    return 'Bloquear $name?';
  }

  @override
  String get blockConfirmBody =>
      'A pessoa não poderá enviar mensagens nem iniciar novas conversas com você, e não será avisada.';

  @override
  String get errRequestPending => 'Aceite o pedido antes de responder.';

  @override
  String get reply => 'Responder';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get edit => 'Editar';

  @override
  String get editing => 'Editando mensagem';

  @override
  String get edited => 'editada';

  @override
  String get editHistory => 'Histórico de edições';

  @override
  String get deleteForMe => 'Apagar para mim';

  @override
  String get deleteForEveryone => 'Apagar para todos';

  @override
  String get deleteForEveryoneBody =>
      'A mensagem é substituída por \"Esta mensagem foi apagada\" para todos nesta conversa. Alguém com um app modificado ainda poderia guardar uma cópia.';

  @override
  String get messageDeleted => 'Esta mensagem foi apagada';

  @override
  String get originalMissing => 'Mensagem original indisponível';

  @override
  String get you => 'Você';

  @override
  String get typing => 'digitando…';

  @override
  String get notSentRetry => 'Não enviada. Toque para tentar de novo.';

  @override
  String get statusSending => 'Enviando';

  @override
  String get statusSent => 'Enviada';

  @override
  String get statusDelivered => 'Entregue';

  @override
  String get statusRead => 'Lida';

  @override
  String get readReceipts => 'Confirmações de leitura';

  @override
  String get readReceiptsHelp =>
      'Se você desativar, também não verá quando outras pessoas lerem suas mensagens.';

  @override
  String get sendingFiles => 'Enviando arquivos…';

  @override
  String get linkPreviews => 'Prévias de links';

  @override
  String get linkPreviewsHelp =>
      'Seu telefone carrega um cartão do primeiro link que você envia, então esse site vê sua conexão. O servidor do Siegel nunca vê o link, e quem recebe não carrega nada.';

  @override
  String get typingIndicators => 'Indicador de digitação';

  @override
  String get typingIndicatorsHelp =>
      'Se você desativar, também não verá quando outras pessoas estiverem digitando.';

  @override
  String get errNotAllowed => 'Isso não é mais possível para esta mensagem.';

  @override
  String get close => 'Fechar';

  @override
  String get safetyNumber => 'Número de segurança';

  @override
  String safetyNumberHelp(String name) {
    return 'Compare estes números com $name ou escaneie o código quando estiverem juntos. Se baterem, ninguém está no meio da conversa de vocês.';
  }

  @override
  String get safetyNumberUnavailable =>
      'O número de segurança ainda não está disponível.';

  @override
  String get scanCode => 'Escanear o código';

  @override
  String get verified => 'Verificado';

  @override
  String get verifiedDone => 'Verificado. O número de segurança confere.';

  @override
  String verifyMismatch(String name) {
    return 'Este código não confere. Escaneie o código de $name para esta conversa.';
  }

  @override
  String keyChanged(String name) {
    return 'O número de segurança de $name mudou, por exemplo porque reinstalou o Siegel ou trocou de celular. Toque para comparar.';
  }

  @override
  String get blockedPeople => 'Pessoas bloqueadas';

  @override
  String get noBlocked => 'Você não bloqueou ninguém.';

  @override
  String get unblock => 'Desbloquear';

  @override
  String get notificationChannel => 'Mensagens';

  @override
  String get errAttestation =>
      'Não foi possível verificar esta cópia do Siegel. Instale pelo Google Play e tente de novo.';

  @override
  String get theme => 'Tema';

  @override
  String get selected => 'Selecionado';

  @override
  String get themeSiegel => 'Selo. O verde do nosso logotipo.';

  @override
  String get themeDrache => 'Dragão. Vermelho intenso, um pouco feroz.';

  @override
  String get themeLoewe => 'Leão. Ouro velho, como um brasão.';

  @override
  String get themeLindwurm =>
      'O dragão-serpente das lendas alpinas. Verde-azulado e escamas.';

  @override
  String get themeSchnee => 'Neve. Azul-claro e tranquilo.';

  @override
  String get themeKrampus => 'O demônio de inverno dos Alpes. Laranja brasa.';

  @override
  String get themeNordlicht => 'Aurora boreal. Violeta com brilho.';

  @override
  String get themeFernweh => 'A vontade de ir para longe. Azul de mar aberto.';

  @override
  String get mute => 'Silenciar notificações';

  @override
  String get messageInfo => 'Dados da mensagem';

  @override
  String sentAt(String when) {
    return 'Enviada $when';
  }

  @override
  String get newGroup => 'Novo grupo';

  @override
  String get groupName => 'Nome do grupo';

  @override
  String get group => 'Grupo';

  @override
  String get addPeople => 'Adicionar pessoas';

  @override
  String get addPeopleHint => '@usuário e depois Adicionar';

  @override
  String get add => 'Adicionar';

  @override
  String get create => 'Criar';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membros',
      one: '1 membro',
    );
    return '$_temp0';
  }

  @override
  String get groupInfo => 'Dados do grupo';

  @override
  String get admin => 'Admin';

  @override
  String get makeAdmin => 'Tornar admin';

  @override
  String get removeAdmin => 'Remover como admin';

  @override
  String get removeFromGroup => 'Remover do grupo';

  @override
  String get leaveGroup => 'Sair do grupo';

  @override
  String get leaveGroupBody =>
      'Você não vai receber novas mensagens deste grupo. A conversa fica neste celular.';

  @override
  String get leftGroup => 'Você não está mais neste grupo.';

  @override
  String get onlyAdminsEditInfo =>
      'Só admins podem mudar o nome e a foto do grupo';

  @override
  String get onlyAdminsAdd => 'Só admins podem adicionar membros';

  @override
  String get rename => 'Renomear';

  @override
  String isTyping(String name) {
    return '$name está digitando…';
  }

  @override
  String get someone => 'Alguém';

  @override
  String evCreated(String actor) {
    return '$actor criou o grupo';
  }

  @override
  String evAdded(String actor, String targets) {
    return '$actor adicionou $targets';
  }

  @override
  String evRemoved(String actor, String targets) {
    return '$actor removeu $targets';
  }

  @override
  String evLeft(String actor) {
    return '$actor saiu';
  }

  @override
  String evRenamed(String actor, String targets) {
    return '$actor renomeou o grupo para $targets';
  }

  @override
  String evAdminAdded(String actor, String targets) {
    return '$actor tornou $targets admin';
  }

  @override
  String evAdminRemoved(String actor, String targets) {
    return '$actor removeu $targets como admin';
  }

  @override
  String evSettings(String actor) {
    return '$actor mudou as configurações do grupo';
  }

  @override
  String get inviteBanner =>
      'Você foi adicionado a este grupo por alguém que não está nos seus contatos. Os membros não verão seu nome até você aceitar.';

  @override
  String get decline => 'Recusar';

  @override
  String get groupAdds => 'Quem pode me adicionar a grupos';

  @override
  String get groupAddsEveryone => 'Todos';

  @override
  String get groupAddsContacts => 'Meus contatos';

  @override
  String get groupAddsHelp =>
      'As demais pessoas enviam um convite para você aceitar ou recusar.';

  @override
  String get muteFor8h => 'Por 8 horas';

  @override
  String get muteFor1w => 'Por 1 semana';

  @override
  String get muteAlways => 'Sempre';

  @override
  String get unmute => 'Reativar som';

  @override
  String mutedUntil(String when) {
    return 'Silenciado até $when';
  }

  @override
  String get muted => 'Silenciado';

  @override
  String get errGroupLeft => 'Você não está mais neste grupo.';

  @override
  String get errGroupTooLarge => 'Os grupos podem ter até 256 membros.';

  @override
  String get errNameInvalid => 'Nomes de grupo têm de 1 a 64 caracteres.';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get orStartChat => 'Ou inicie uma conversa com o @usuário de alguém';

  @override
  String get errPeerOutdated =>
      'Alguém que você adicionou tem uma versão antiga do Siegel. É preciso atualizar antes de entrar em um grupo.';

  @override
  String get resendCode => 'Reenviar código';

  @override
  String resendIn(String time) {
    return 'Reenviar código em $time';
  }

  @override
  String get codeResent => 'Código reenviado.';

  @override
  String get errResendTooSoon =>
      'Aguarde um pouco antes de pedir outro código.';

  @override
  String get updateAvailable => 'Há uma nova versão do Siegel.';

  @override
  String get update => 'Atualizar';

  @override
  String get later => 'Depois';

  @override
  String get updateRequired =>
      'Esta versão do Siegel não é mais compatível. Atualize para continuar usando.';

  @override
  String get myLink => 'Meu link';

  @override
  String get myLinkSubtitle =>
      'Quem abrir conversa com você na hora, sem pedido.';

  @override
  String get myLinkHelp =>
      'Qualquer pessoa com este link ou código pode iniciar uma conversa com você sem pedido de mensagem. Escanear pessoalmente também verifica você.';

  @override
  String get showLink => 'Mostrar código';

  @override
  String get share => 'Compartilhar';

  @override
  String get resetLink => 'Redefinir link';

  @override
  String get resetLinkBody =>
      'Seu link e código antigos deixam de pular o pedido de mensagem. Compartilhe o novo com quem você quer que fale com você.';

  @override
  String get scanQr => 'Escanear um QR code';

  @override
  String get errLinkInvalid => 'Isso não é um link do Siegel.';

  @override
  String get errLinkKeyMismatch =>
      'Este link não corresponde à chave desta pessoa. Não confie nesta conversa; peça um link novo.';

  @override
  String joinGroupTitle(String name) {
    return 'Entrar em $name?';
  }

  @override
  String get join => 'Entrar';

  @override
  String get inviteLinks => 'Links de convite';

  @override
  String get newInviteLink => 'Criar link de convite';

  @override
  String get inviteLinkHelp =>
      'Qualquer pessoa com este link ou código pode entrar no grupo na hora, durante uma semana. Depois você pode remover pessoas ou revogar o link.';

  @override
  String expiresOn(String when) {
    return 'Expira $when';
  }

  @override
  String get revoke => 'Revogar';

  @override
  String get errLinkStale =>
      'O grupo acabou de mudar. Tente o link de novo daqui a pouco.';

  @override
  String get errGroupOutOfSync =>
      'Este grupo está dessincronizado neste aparelho, então não dá para enviar mudanças nele. Por enquanto, outro admin pode fazer a mudança.';

  @override
  String get errInviteNotFound => 'Este link expirou ou foi revogado.';

  @override
  String get errAlreadyMember => 'Você já está neste grupo.';

  @override
  String get voiceMessage => 'Mensagem de voz';

  @override
  String get recordVoice => 'Gravar uma mensagem de voz';

  @override
  String get recording => 'Gravando';

  @override
  String get attachAudio => 'Enviar um arquivo de áudio';

  @override
  String get micDenied =>
      'O Siegel precisa do microfone para gravar mensagens de voz. Você pode permitir nas configurações do sistema.';

  @override
  String get play => 'Reproduzir';

  @override
  String get pause => 'Pausar';

  @override
  String get errAttachmentExpired =>
      'Este anexo não está mais no servidor. Peça para quem enviou mandar de novo.';

  @override
  String get errAttachmentCorrupt =>
      'Este anexo foi danificado no caminho e não pode ser aberto.';

  @override
  String get errAttachmentTooLarge => 'Os arquivos podem ter até 1 GB.';

  @override
  String get keepTabOpen =>
      'Mantenha esta aba aberta até o envio terminar: fechar ou sair dela interrompe o envio.';

  @override
  String get errUploadFailed => 'O envio não terminou. Tente de novo.';

  @override
  String get profilePhoto => 'Foto do perfil';

  @override
  String get choosePhoto => 'Escolher uma foto';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get errAvatarInvalid => 'Essa imagem não pode ser usada. Tente outra.';

  @override
  String evAvatar(String actor) {
    return '$actor mudou a foto do grupo';
  }

  @override
  String get themeEdelweiss =>
      'Edelvais, a flor-estrela dos Alpes. Branco neve até prata.';

  @override
  String get photo => 'Foto';

  @override
  String get video => 'Vídeo';

  @override
  String get file => 'Arquivo';

  @override
  String get attach => 'Anexar';

  @override
  String get download => 'Baixar';

  @override
  String get open => 'Abrir';

  @override
  String get saveToDevice => 'Salvar no aparelho';

  @override
  String get forward => 'Encaminhar';

  @override
  String get forwardTo => 'Encaminhar para…';

  @override
  String get forwarded => 'Encaminhada';

  @override
  String get compressVideoMust =>
      'Este vídeo tem mais de 1 GB, o máximo que o Siegel envia. Escolha uma qualidade menor para enviá-lo.';

  @override
  String get videoQuality => 'Enviar o vídeo em';

  @override
  String get qualityStandard => 'Qualidade padrão';

  @override
  String get qualityStandardHelp => 'Menor e mais rápido de enviar';

  @override
  String get qualityHd => 'HD';

  @override
  String get qualityHdHelp => 'Mais nítido, quase o dobro do tamanho';

  @override
  String get qualityOriginal => 'Original';

  @override
  String qualityOriginalHelp(String size) {
    return 'Como está: $size';
  }

  @override
  String get autoDownload => 'Download automático';

  @override
  String get autoDownloadHelp =>
      'O que é baixado sozinho ao chegar. Mensagens de voz são baixadas ao tocar.';

  @override
  String get onWifi => 'No Wi-Fi';

  @override
  String get onMobile => 'Nos dados móveis';

  @override
  String get photos => 'Fotos';

  @override
  String get videos => 'Vídeos';

  @override
  String get files => 'Arquivos';

  @override
  String get none => 'Nada';

  @override
  String get errAttachmentInvalid => 'Esse arquivo não pode ser enviado.';

  @override
  String get findContacts => 'Encontrar contatos';

  @override
  String get findContactsIntro =>
      'Veja quais pessoas dos contatos do seu celular usam o Siegel e ativaram \"Permitir que me encontrem pelo meu número\". Os números são verificados de um jeito que o servidor não os vê, e nada dos seus contatos fica guardado lá.';

  @override
  String get checkContacts => 'Verificar meus contatos';

  @override
  String get contactsDenied =>
      'O Siegel não consegue ler seus contatos. Você pode permitir nas configurações do celular.';

  @override
  String get noContactsFound =>
      'Nenhum dos seus contatos pode ser encontrado ainda. Eles aparecem aqui quando ativarem \"Permitir que me encontrem pelo meu número\".';

  @override
  String get discoverable => 'Permitir que me encontrem pelo meu número';

  @override
  String get discoverableHelp =>
      'Quem tem seu número nos contatos pode ver seu @usuário. Seu número não é mostrado a ninguém.';

  @override
  String get myNumberTitle => 'Seu número de celular';

  @override
  String get myNumberHelp => 'O número com que você se cadastrou';

  @override
  String get errPhoneMismatch =>
      'Este não é o número com que esta conta foi cadastrada.';

  @override
  String get sourceCode => 'Código-fonte';

  @override
  String get sourceCodeHelp => 'O Siegel é software livre (AGPL-3.0)';

  @override
  String get changeNumber => 'Mudar número';

  @override
  String get changeNumberHelp =>
      'Suas conversas, grupos, contatos e @usuário continuam como estão. Ninguém é avisado do seu novo número.';

  @override
  String get newNumber => 'Novo número de celular';

  @override
  String numberChanged(String number) {
    return 'Seu número agora é $number.';
  }

  @override
  String get noNumber =>
      'Sem número de celular: adicione um para poder recuperar sua conta';

  @override
  String get numberRemovedTitle => 'Seu número passou para outra conta';

  @override
  String get numberRemovedBody =>
      'Seu número foi verificado em outra conta do Siegel. Sua conta continua funcionando; adicione um número em Configurações para poder recuperá-la depois.';

  @override
  String get errNumberChangeTooSoon =>
      'Você pode mudar seu número uma vez a cada 7 dias.';

  @override
  String get errNumberSame => 'Esse já é o seu número.';

  @override
  String get skTitle => 'O que o Siegel sabe sobre mim';

  @override
  String get skHelp => 'Tudo o que o servidor guarda sobre a sua conta';

  @override
  String get skIntro =>
      'Isto é tudo o que o servidor do Siegel guarda sobre a sua conta, consultado agora mesmo. Ele não consegue ler as suas mensagens, os seus contatos nem o seu perfil.';

  @override
  String get skAccount => 'Conta';

  @override
  String get skCreated => 'Conta criada';

  @override
  String get skPhone => 'Número de telefone';

  @override
  String skPhoneHash(String hash) {
    return 'Guardado apenas como um código que não pode ser convertido de volta no seu número: $hash';
  }

  @override
  String get skNumberChanged => 'Última mudança de número';

  @override
  String get skUsername => 'Nome de usuário';

  @override
  String skUsernameSince(String username, String day) {
    return '@$username, desde $day';
  }

  @override
  String get skReleased =>
      'Nomes de usuário antigos que você ainda pode recuperar';

  @override
  String get skIdentityKey => 'Chave de identidade';

  @override
  String skIdentityKeyHelp(String key) {
    return 'Pública. Outras pessoas a usam para confirmar que as mensagens vêm de você: $key';
  }

  @override
  String get skOn => 'Ativado';

  @override
  String get skOff => 'Desativado';

  @override
  String get skProfile => 'Perfil';

  @override
  String get skProfileStored =>
      'O seu nome e recado, criptografados. Só as pessoas com quem você conversa podem lê-los.';

  @override
  String get skProfilePicture => 'Foto do perfil';

  @override
  String get skPictureStored =>
      'Criptografada. Só as pessoas com quem você conversa podem vê-la.';

  @override
  String get skChecked => 'Números de contatos verificados recentemente';

  @override
  String skCheckedCount(int count) {
    return '$count. Só quantos, nunca quais.';
  }

  @override
  String get skDevices => 'Dispositivos';

  @override
  String get skThisDevice => 'Este telefone';

  @override
  String get skOtherDevice => 'Outro dispositivo';

  @override
  String skLastSeen(String platform, String day) {
    return '$platform, última conexão em $day';
  }

  @override
  String skQueued(int count) {
    return 'Mensagens criptografadas aguardando: $count';
  }

  @override
  String skKeys(int count) {
    return 'Chaves para iniciar conversas: $count';
  }

  @override
  String get skPushYes => 'Token de notificações: guardado';

  @override
  String get skPushNo => 'Token de notificações: nenhum';

  @override
  String get skCopyJson => 'Copiar como JSON';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens não lidas',
      one: '1 mensagem não lida',
    );
    return '$_temp0';
  }

  @override
  String get messageOptions => 'Opções da mensagem';

  @override
  String get themeKraehe => 'Corvo. Azul meia-noite até preto.';

  @override
  String get chatBackground => 'Fundo da conversa';

  @override
  String get backgroundPattern => 'O padrão do tema';

  @override
  String get backgroundPlain => 'Liso';

  @override
  String get backgroundPhoto => 'Minha foto';

  @override
  String get archive => 'Arquivar';

  @override
  String get unarchive => 'Desarquivar';

  @override
  String get archived => 'Arquivadas';

  @override
  String get noArchived => 'Nenhuma conversa arquivada.';

  @override
  String unreadChats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversas com mensagens não lidas',
      one: '1 conversa com mensagens não lidas',
    );
    return '$_temp0';
  }

  @override
  String get deleteChat => 'Apagar conversa';

  @override
  String deleteChatTitle(String name) {
    return 'Apagar a conversa com $name?';
  }

  @override
  String get deleteChatBody =>
      'As mensagens são apagadas deste telefone. Se a pessoa escrever de novo, a conversa volta.';

  @override
  String leaveAndDeleteTitle(String name) {
    return 'Sair de $name e apagar a conversa?';
  }

  @override
  String get leaveAndDeleteBody =>
      'Os membros verão que você saiu. As mensagens são apagadas deste telefone.';

  @override
  String get moreReactions => 'Mais reações';

  @override
  String get sticker => 'Figurinha';

  @override
  String get stickers => 'Figurinhas';

  @override
  String get emoji => 'Emojis';

  @override
  String get keyboard => 'Teclado';

  @override
  String get textSize => 'Tamanho do texto';

  @override
  String get textSizeDefault => 'Padrão';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeXl => 'Muito grande';

  @override
  String get myStickers => 'Minhas';

  @override
  String get noStickers =>
      'Crie uma a partir de uma foto, ou toque e segure uma figurinha numa conversa para adicioná-la aqui.';

  @override
  String get stickerFromPhoto => 'De uma foto';

  @override
  String get importStickerPack => 'Importar pacote';

  @override
  String removeStickerPack(String pack) {
    return 'Remover o pacote $pack';
  }

  @override
  String get removeSticker => 'Remover esta figurinha?';

  @override
  String get addToMyStickers => 'Adicionar às minhas figurinhas';

  @override
  String get stickerAdded => 'Adicionada às suas figurinhas.';

  @override
  String get errStickerInvalid =>
      'Isso não pode ser uma figurinha: WebP ou PNG, até 1 MB.';

  @override
  String get termsAndGuidelines => 'Termos e diretrizes da comunidade';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get terms => 'Termos';

  @override
  String get guidelines => 'Diretrizes';

  @override
  String get agreeToTerms => 'Ao continuar, você aceita nossos';

  @override
  String get birthMonth => 'Mês de nascimento';

  @override
  String get birthYear => 'Ano de nascimento';

  @override
  String get birthTitle => 'Quando você nasceu?';

  @override
  String get birthWhy =>
      'O Siegel protege menores de 18: desconhecidos não podem encontrá-los pelo @usuário, e só os contatos deles podem adicioná-los a grupos. Sua data de nascimento fica neste telefone; só sabemos se você tem menos de 18.';

  @override
  String tooYoung(int age) {
    return 'O Siegel é para pessoas com $age anos ou mais.';
  }

  @override
  String get groupAddsMinor => 'Só contatos: você tem menos de 18.';

  @override
  String get skMinor => 'Menor de 18';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get tapToView => 'De alguém que você não aceitou. Toque para ver.';

  @override
  String get report => 'Denunciar';

  @override
  String get reportGroup => 'Denunciar grupo';

  @override
  String get reportWhy => 'O que está errado?';

  @override
  String get reportSpam => 'Spam ou golpe';

  @override
  String get reportHarassment => 'Assédio ou ameaças';

  @override
  String get reportHate => 'Ódio';

  @override
  String get reportChildSafety => 'Conteúdo sexual envolvendo menor';

  @override
  String get reportNonConsensual => 'Outro conteúdo sexual sem consentimento';

  @override
  String get reportViolence => 'Violência ou terrorismo';

  @override
  String get reportImpersonation => 'Fingindo ser outra pessoa';

  @override
  String get reportOther => 'Outra coisa';

  @override
  String get reportChildSafetyHelp =>
      'Analisamos esses primeiro, em até 24 horas. Se você tem menos de 18, conte também a um adulto de confiança. Você não fez nada de errado.';

  @override
  String reportMessages(int count, int max) {
    return 'Mensagens a enviar ($count de $max)';
  }

  @override
  String get reportReadable =>
      'Estas mensagens serão enviadas aos moderadores do Siegel, legíveis. A pessoa não saberá quem a denunciou.';

  @override
  String get reportNote => 'Algo mais que devemos saber? (opcional)';

  @override
  String reportAlsoBlock(String name) {
    return 'Bloquear $name também';
  }

  @override
  String get reportSend => 'Enviar denúncia';

  @override
  String get reportSent => 'Obrigado. Sua denúncia foi enviada.';

  @override
  String get reportAndBlock => 'Denunciar e bloquear';

  @override
  String get errReportsUnavailable =>
      'As denúncias ainda não estão disponíveis. Escreva para o endereço na página de Termos.';

  @override
  String get errReportInvalid => 'Não foi possível enviar a denúncia.';

  @override
  String get suspendedTitle => 'Sua conta está suspensa';

  @override
  String suspendedUntil(String date) {
    return 'Você não pode enviar nem receber mensagens até $date.';
  }

  @override
  String noticeRule(String rule) {
    return 'Regra: $rule';
  }

  @override
  String get appealHow =>
      'Acha que é um erro? Escreva para o endereço na nossa página de Termos. Uma pessoa analisa cada recurso.';

  @override
  String get usernameRemoved =>
      'Nossos moderadores removeram seu @usuário. Escolha um novo.';

  @override
  String get errNumberBanned =>
      'Este número não pode usar o Siegel. Acha que é um erro? Escreva para o endereço na nossa página de Termos.';

  @override
  String get stickerText => 'Texto';

  @override
  String get editSticker => 'Editar figurinha';

  @override
  String get addText => 'Adicionar texto';

  @override
  String get stickerTextHelp =>
      'Arraste o texto para movê-lo; toque duas vezes para alterá-lo.';

  @override
  String get removeText => 'Remover texto';

  @override
  String get importStickers => 'Importar';

  @override
  String get fromWhatsApp => 'Do WhatsApp';

  @override
  String get whatsappStickers => 'Figurinhas do WhatsApp';

  @override
  String get noWhatsAppStickers =>
      'Nenhuma figurinha do WhatsApp aí. Da próxima vez, escolha a pasta chamada “WhatsApp Stickers”.';

  @override
  String stickersAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count figurinhas adicionadas.',
      one: '1 figurinha adicionada.',
      zero: 'Nenhuma figurinha encontrada.',
    );
    return '$_temp0';
  }

  @override
  String reportsReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Analisamos $count das suas denúncias. Obrigado por nos avisar.',
      one: 'Analisamos sua denúncia. Obrigado por nos avisar.',
    );
    return '$_temp0';
  }

  @override
  String get linkedDevices => 'Dispositivos conectados';

  @override
  String get linkedDevicesHint => 'Use o Siegel num navegador';

  @override
  String get linkedDevicesHelp =>
      'Use o Siegel em até 4 outros dispositivos, como um navegador em web.siegel.schlk.in. Eles recebem as mensagens novas a partir da conexão, não o seu histórico.';

  @override
  String get thisIsLinked =>
      'Este é um dispositivo conectado. Conecte ou desconecte dispositivos pelo seu telefone.';

  @override
  String get mainPhone => 'Telefone';

  @override
  String get thisDevice => 'Este dispositivo';

  @override
  String lastActive(String day) {
    return 'Ativo pela última vez em $day';
  }

  @override
  String get linkDevice => 'Conectar um dispositivo';

  @override
  String linkDeviceTitle(String name) {
    return 'Conectar $name?';
  }

  @override
  String get linkDeviceBody =>
      'Ele poderá ler e enviar suas mensagens a partir de agora, até você desconectá-lo. Conecte só dispositivos de confiança.';

  @override
  String deviceLinked(String name) {
    return '$name está conectado.';
  }

  @override
  String get unlink => 'Desconectar';

  @override
  String unlinkTitle(String name) {
    return 'Desconectar $name?';
  }

  @override
  String get unlinkBody =>
      'Ele para de receber suas mensagens na hora e apaga tudo o que tinha.';

  @override
  String get tooManyDevices =>
      'Você pode conectar até 4 dispositivos. Desconecte um primeiro.';

  @override
  String get errLinkExpired =>
      'Esse código expirou. Mostre um novo no dispositivo e escaneie de novo.';

  @override
  String get searchCountry => 'Procure um país ou código';

  @override
  String get chooseCountry => 'Escolha seu país';

  @override
  String get phoneHintNational => 'Seu número, como você discaria no seu país';

  @override
  String smsGoesTo(String number, String country) {
    return 'Enviaremos o SMS para $number ($country).';
  }

  @override
  String get webPinCreateTitle => 'Escolha um PIN para este navegador';

  @override
  String get webPinCreateBody =>
      'O Siegel pede o PIN toda vez que você abrir aqui. De 4 a 6 dígitos. Ele fica neste navegador; se você esquecer, conecte o navegador de novo.';

  @override
  String get webPinConfirm => 'Digite de novo';

  @override
  String get webPinMismatch => 'Os PINs não são iguais.';

  @override
  String get webPinEnterTitle => 'Digite seu PIN';

  @override
  String webPinWrong(int left) {
    return 'PIN errado. Restam $left tentativas antes de o Siegel esquecer este navegador.';
  }

  @override
  String get webUnlock => 'Desbloquear';

  @override
  String get webForgotPin => 'Esqueceu o PIN? Conectar de novo';

  @override
  String get webLinkTitle => 'Conecte este navegador';

  @override
  String get webLinkBody =>
      'No celular, abra o Siegel → Configurações → Dispositivos conectados → Conectar um dispositivo e escaneie este código.';

  @override
  String get webLinkWaiting => 'Esperando seu celular…';

  @override
  String get webExpired =>
      'Este navegador ficou 14 dias sem uso e foi desconectado. Conecte de novo pelo celular.';

  @override
  String get unlinkThisBrowser => 'Desconectar este navegador';

  @override
  String get unlinkThisBrowserBody =>
      'O Siegel esquece suas conversas neste navegador. Seu celular e sua conta continuam como estão.';

  @override
  String get webPinLabel => 'PIN (de 4 a 6 dígitos)';

  @override
  String get errVideoCompress =>
      'Não deu para diminuir este vídeo, ou ele ainda tem mais de 1 GB. Corte-o antes ou envie um mais curto.';

  @override
  String get mostUsedStickers => 'Mais usados';

  @override
  String get webNotifications => 'Notificações neste navegador';

  @override
  String get webNotificationsHelp =>
      'Com a aba fechada, um aviso diz que há uma mensagem esperando. Ele não diz de quem nem o quê: nosso servidor não sabe.';

  @override
  String get webNotificationsBlocked =>
      'O navegador não permitiu notificações do Siegel. Permita nas configurações do site e tente de novo.';

  @override
  String get noChatOpen => 'Escolha uma conversa à esquerda.';

  @override
  String get camera => 'Câmera';

  @override
  String get viewOnce => 'Ver uma vez';

  @override
  String get viewOncePhoto => 'Foto · ver uma vez';

  @override
  String get viewOnceOpened => 'Aberta';

  @override
  String get viewOnceExpired => 'Não foi aberta a tempo';

  @override
  String get viewOnceOpenHint => 'Abre uma vez e some';

  @override
  String get viewOnceOnPhone =>
      'Fotos de visualização única abrem só no celular.';

  @override
  String get viewOnceHelp =>
      'A pessoa pode abrir uma vez, no celular, com capturas de tela bloqueadas; depois some para os dois. Se não for aberta em 14 dias, também some. Ainda assim, alguém poderia fotografar a tela com outra câmera.';

  @override
  String get errViewOnceGone =>
      'Esta foto de visualização única não pode ser aberta de novo.';

  @override
  String get gifs => 'GIFs';

  @override
  String get searchGifs => 'Pesquisar no GIPHY';

  @override
  String get noGifs => 'Nenhum GIF encontrado.';

  @override
  String get gifsUnavailable =>
      'Os GIFs não estão disponíveis agora. Tente mais tarde.';

  @override
  String get gifsPrivacy =>
      'As pesquisas passam pelo servidor do Siegel, então o GIPHY nunca vê você. O GIF é enviado com criptografia de ponta a ponta, como uma foto.';

  @override
  String get savedMessages => 'Mensagens salvas';

  @override
  String get scrollToBottom => 'Ir para a mensagem mais recente';

  @override
  String get haveAccount => 'Já tenho uma conta';

  @override
  String get signInTitle => 'Entrar';

  @override
  String get signInHelp =>
      'Trocando de celular? Digite o número da sua conta. Seu @usuário continua o mesmo, então as pessoas ainda podem falar com você, e os grupos te adicionam de volta quando os membros ficam online. Se você definiu um PIN de bloqueio de registro, ele será pedido.\n\nConversas e contatos não são transferidos: eles ficam só no seu celular. O celular antigo é desconectado e as conversas dele são apagadas.';

  @override
  String get location => 'Localização';

  @override
  String get openInMaps => 'Abrir no mapa';

  @override
  String get sendLocationTitle => 'Enviar sua localização?';

  @override
  String sendLocationBody(int meters) {
    return 'Precisão de cerca de $meters m. Todos nesta conversa vão vê-la.';
  }

  @override
  String get errLocation =>
      'Não foi possível obter sua localização. Verifique se a localização está ativada e se o Siegel pode usá-la.';

  @override
  String get searchMessages => 'Buscar mensagens';

  @override
  String get noMessagesFound => 'Nenhuma mensagem encontrada';

  @override
  String get noAppToOpen =>
      'Nenhum app deste telefone abre esse tipo de arquivo. Salve-o com o botão de download.';

  @override
  String get liveLocation => 'Localização em tempo real';

  @override
  String liveUntil(String time) {
    return 'Em tempo real até $time';
  }

  @override
  String get liveEnded => 'Localização em tempo real encerrada';

  @override
  String get stopSharing => 'Parar de compartilhar';

  @override
  String get currentLocation => 'Localização atual';

  @override
  String liveFor(int minutes) {
    return 'Em tempo real, $minutes min';
  }

  @override
  String get sharingLiveLocation =>
      'Compartilhando sua localização em tempo real';

  @override
  String get savePhotos => 'Salvar fotos baixadas';

  @override
  String get savePhotosHelp =>
      'Uma foto que você baixa pela seta também vai para a galeria do celular (Pictures/Siegel).';

  @override
  String get savedToGallery => 'Salva na sua galeria';

  @override
  String get viewPhoto => 'Ver foto';

  @override
  String get archivedHint =>
      'Arquivada. Puxe a lista de conversas para baixo para ver as arquivadas.';

  @override
  String get sendTo => 'Enviar para…';

  @override
  String get addToStickers => 'Adicionar às minhas figurinhas';

  @override
  String get reactions => 'Reações';

  @override
  String get today => 'Hoje';

  @override
  String get yesterday => 'Ontem';

  @override
  String get searchInChat => 'Buscar nesta conversa';

  @override
  String get repairChat => 'Reparar conversa';

  @override
  String get repairChatHelp =>
      'Se suas mensagens pararem de chegar a esta pessoa enquanto as dela ainda chegam a você, isto inicia uma nova sessão segura com ela e reenvia as mensagens que ela não recebeu. Seu histórico continua.';

  @override
  String chatRepaired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conversa reparada. $count mensagens reenviadas.',
      one: 'Conversa reparada. 1 mensagem reenviada.',
      zero: 'Conversa reparada.',
    );
    return '$_temp0';
  }

  @override
  String get tapToRemove => 'Toque para remover';
}
