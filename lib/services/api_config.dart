/// Configurações de acesso à API.
/// A publishable key é feita para ficar no app. NUNCA coloque aqui uma
/// chave que comece com "sb_secret_".
class ApiConfig {
  ApiConfig._(); // impede criar objetos desta classe

  static const String supabaseUrl = 'https://xyqkddtjffekdwfdkfaa.supabase.co';

  static const String chavePublica =
      'sb_publishable_n9SBbVk71LIabAxF3tnp0g_uZqfYuWg';

  /// Verdadeiro quando os valores acima já foram preenchidos.
  static bool get configurada =>
      !supabaseUrl.contains('SEU-PROJETO') &&
      !chavePublica.contains('SUA_CHAVE');
}
