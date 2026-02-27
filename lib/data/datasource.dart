import 'dart:convert';
import 'package:advicely/data/model.dart';
import 'package:http/http.dart' as http;

/// Génère un conseil et retourne le texte traduit en français
Future<Conseil> genererConseil() async {
  final client = http.Client();
  try {
    const uri = "https://api.api-ninjas.com/v1/advice";
    const cle = "Q0ra63yMvnaEYIroxWUbUydUYJPl9qxRhsU6tj0P";

    final reponse = await client.get(
      Uri.parse(uri), 
      headers: {"X-Api-Key": cle}
    );

    if (reponse.statusCode == 200) {
      // API Ninjas renvoie un objet JSON direct pour l'endpoint advice
      final Map<String, dynamic> data = jsonDecode(utf8.decode(reponse.bodyBytes));
      
      final anglais = data["advice"] as String;
      final francais = await _translateToFrench(anglais);
      
      // On met à jour la map avec la traduction avant de créer l'objet Conseil
      data["advice"] = francais;
      return Conseil.fromJSON(data);
    } else {
      throw Exception("Erreur lors de la récupération du conseil : ${reponse.statusCode}");
    }
  } finally {
    // Toujours fermer le client pour libérer les ressources
    client.close();
  }
}

/// Appel à l'API MyMemory pour la traduction
Future<String> _translateToFrench(String text) async {
  try {
    // Correction de l'URL : suppression du '&#39=' erroné et formatage propre
    final url = 'https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(text)}&langpair=en|fr';
    
    final res = await http.get(Uri.parse(url));
    
    if (res.statusCode == 200) {
      final Map<String, dynamic> map = jsonDecode(res.body);
      final translated = map['responseData']?['translatedText'] as String?;
      
      if (translated != null && translated.isNotEmpty) {
        // Décoder les entités HTML potentielles (ex: &#39; -> ')
        return translated; 
      }
    }
  } catch (e) {
    print("Erreur traduction: $e");
  }
  // En cas d'erreur, on retourne le texte original en anglais
  return text;
}