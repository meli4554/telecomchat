class AppStrings {
  const AppStrings._();

  // App
  static const String appName = 'TelecomChat';
  static const String appSlogan = 'A comunidade dos técnicos de telecom';

  // Auth
  static const String login = 'Entrar';
  static const String register = 'Criar Conta';
  static const String email = 'E-mail';
  static const String password = 'Senha';
  static const String confirmPassword = 'Confirmar Senha';
  static const String name = 'Nome completo';
  static const String phone = 'Telefone';
  static const String city = 'Cidade';
  static const String state = 'Estado';
  static const String company = 'Empresa';
  static const String specialty = 'Especialidade';
  static const String forgotPassword = 'Esqueceu a senha?';
  static const String noAccount = 'Não tem conta?';
  static const String hasAccount = 'Já tem conta?';
  static const String registerHere = 'Cadastre-se';
  static const String loginHere = 'Faça login';

  // Feed
  static const String feed = 'Feed';
  static const String newPost = 'Nova Postagem';
  static const String whatsHappening = 'O que tá rolando na obra?';
  static const String like = 'Curtir';
  static const String comment = 'Comentar';
  static const String comments = 'Comentários';
  static const String share = 'Compartilhar';

  // Ranking
  static const String ranking = 'Ranking';
  static const String weekly = 'Semanal';
  static const String monthly = 'Mensal';
  static const String allTime = 'Geral';
  static const String points = 'pontos';
  static const String yourPosition = 'Sua posição';

  // Chat
  static const String chat = 'Chat';
  static const String chatRooms = 'Salas de Chat';
  static const String typeMessage = 'Digite uma mensagem...';
  static const String online = 'online';

  // Help
  static const String help = 'Ajuda';
  static const String askForHelp = 'Pedir Ajuda';
  static const String helpRequests = 'Pedidos de Ajuda';
  static const String respond = 'Responder';
  static const String solved = 'Resolvido';
  static const String urgent = 'Urgente';

  // Profile
  static const String profile = 'Perfil';
  static const String editProfile = 'Editar Perfil';
  static const String logout = 'Sair';
  static const String bio = 'Bio';

  // Subscription
  static const String goPremium = 'Seja Premium';
  static const String premiumTitle = 'TelecomChat Premium';
  static const String premiumPrice = 'R\$ 5,90/mês';
  static const String premiumDescription =
      'Chat ilimitado, ajuda ilimitada, ranking completo e badge exclusivo!';

  // Errors
  static const String genericError = 'Algo deu errado. Tente novamente.';
  static const String noInternet = 'Sem conexão com a internet.';
  static const String sessionExpired = 'Sua sessão expirou. Faça login novamente.';
  static const String invalidCredentials = 'E-mail ou senha incorretos.';
  static const String emailInUse = 'Este e-mail já está cadastrado.';

  // Validation
  static const String requiredField = 'Campo obrigatório';
  static const String invalidEmail = 'E-mail inválido';
  static const String passwordTooShort = 'Senha deve ter pelo menos 6 caracteres';
  static const String passwordsDontMatch = 'As senhas não coincidem';

  // Specialties
  static const List<String> specialties = [
    'Fibra Óptica',
    'Cabeamento Estruturado',
    'GPON/EPON',
    'RF/Micro-ondas',
    'Redes Wireless',
    'CFTV/Segurança',
    'Telefonia',
    'Data Center',
    'Torres e Antenas',
    'Projeto Telecom',
    'Outro',
  ];

  // Brazilian states
  static const List<String> states = [
    'AC', 'AL', 'AP', 'AM', 'BA', 'CE', 'DF', 'ES', 'GO',
    'MA', 'MT', 'MS', 'MG', 'PA', 'PB', 'PR', 'PE', 'PI',
    'RJ', 'RN', 'RS', 'RO', 'RR', 'SC', 'SP', 'SE', 'TO',
  ];
}
