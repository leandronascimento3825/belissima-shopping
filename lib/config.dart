/// Configuração do banco de dados (Firebase Firestore via REST).
///
/// PENDENTE — preencher quando o projeto Firebase da Belíssima existir:
/// 1. Entrar em console.firebase.google.com com belissimashopping@gmail.com
/// 2. Criar projeto novo "Belíssima Shopping" (NÃO usar o projeto
///    'To Brocado' to-brocado-c85c7, que é da hamburgueria)
/// 3. Criar Firestore Database (modo produção, região southamerica-east1)
/// 4. Adicionar app Web e copiar projectId + apiKey para cá
/// 5. Nas regras do Firestore, liberar criação pública SÓ na coleção
///    de afiliados, por exemplo:
///
///    rules_version = '2';
///    service cloud.firestore {
///      match /databases/{database}/documents {
///        match /belissima_afiliados/{doc} {
///          allow create: if true;
///          allow read, update, delete: if false;
///        }
///      }
///    }
///
/// Enquanto projectId/apiKey estiverem vazios, o formulário de afiliado
/// funciona pelo WhatsApp (igual ao site atual) e nada é salvo no banco.
class FirebaseConfig {
  static const projectId = 'belissimashopping-6b0bf';
  static const apiKey = 'AIzaSyARtea9er6D3FElNuw-YIj7k-NDO0GuDuk'; // chave Web pública
  static const colecaoAfiliados = 'belissima_afiliados';

  static bool get configurado => projectId.isNotEmpty && apiKey.isNotEmpty;
}
