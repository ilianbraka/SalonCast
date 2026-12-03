# SalonCast pour iPhone

SalonCast ouvre des pages HTTPS et envoie un flux vidéo au lecteur intégré d’un Chromecast, y compris les modèles livrés sans télécommande. Le Chromecast télécharge la vidéo directement depuis sa source. Pendant la lecture, l’iPhone peut se verrouiller. L’application cible iOS 16 ou ultérieur.

## Préparer Windows une seule fois

1. Installez les composants Apple et AltServer en suivant le [guide Windows d’AltStore Classic](https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows).
2. Branchez l’iPhone déverrouillé au PC par USB. Touchez **Se fier** si iOS le demande. Dans iTunes, sélectionnez l’iPhone, activez la synchronisation Wi-Fi et appliquez la modification.
3. Dans la zone de notification de Windows, ouvrez AltServer, choisissez **Install AltStore**, puis votre iPhone. Saisissez votre compte Apple dans la fenêtre d’AltServer.
4. Sur l’iPhone, approuvez le profil du compte dans **Réglages → Général → VPN et gestion de l’appareil**. Activez le **Mode développeur** dans **Confidentialité et sécurité** et confirmez après le redémarrage.

## Installer et renouveler SalonCast depuis l’iPhone

1. Dans Safari, ouvrez le dépôt GitHub de SalonCast, puis **Actions → Compiler SalonCast pour iPhone**. Ouvrez la dernière exécution réussie. Pour lancer une nouvelle compilation, utilisez **Run workflow** depuis la page du workflow.
2. Connecté à GitHub, téléchargez **SalonCast-iPhone** dans la section **Artifacts**. Dans **Fichiers**, touchez le ZIP téléchargé pour en extraire **SalonCast.ipa**.
3. Le PC étant réveillé avec AltServer actif sur le même Wi-Fi, ouvrez **AltStore → My Apps → +**, puis sélectionnez **SalonCast.ipa**. Une fois l’installation terminée, ouvrez **SalonCast** depuis l’écran d’accueil.
4. Choisissez votre Chromecast avec l’icône Cast et autorisez le réseau local. Touchez **Essayer sur ma TV → Lire maintenant**. Quand la vidéo démarre, verrouillez l’iPhone pour vérifier la lecture autonome.
5. Avec un compte Apple gratuit, renouvelez la signature avant sept jours. AltStore tente le renouvellement automatiquement. Dans **My Apps**, **Refresh All** permet de le déclencher depuis l’iPhone quand le PC est réveillé et AltServer actif. Pour regarder une vidéo déjà envoyée en lecture directe, le PC peut être éteint.

## Lire une vidéo depuis un site

Collez l’adresse d’une page dans la barre du navigateur. Lancez le lecteur du site, puis touchez **Vidéos**. Choisissez le flux par son nom et son domaine. **Lire maintenant** démarre une nouvelle file et **Ajouter à la file TV** place la vidéo après celles déjà prévues. Une file vide démarre avec la première vidéo. Vous pouvez aussi coller directement une adresse HTTPS qui se termine par MP4, M4V, WebM ou M3U8, y compris avec des paramètres après le nom du fichier.

Les nouvelles fenêtres sont bloquées dans le navigateur intégré. Une liste locale filtre aussi les requêtes vers quatre domaines publicitaires tiers. Pour une bannière flottante qui reste affichée, choisissez **… → Masquer un panneau sur la page**, puis touchez le panneau dans la page principale. Rechargez la page pour le rétablir. Un clic qui devrait légitimement ouvrir un nouvel onglet est lui aussi bloqué. Le filtre ne s’applique pas à Safari ni aux publicités intégrées dans la vidéo.

Pour conserver un passage, utilisez **… → Mémoriser ce passage TV**. **Reprendre au repère** relance la vidéo à la position enregistrée et remplace la file actuelle. L’app conserve un seul repère sur l’iPhone, avec l’adresse exacte du flux. Vous pouvez l’effacer dans le même menu. Un lien temporaire peut expirer entre deux lectures.

## Partager une adresse depuis Safari

Dans **Raccourcis** sur l’iPhone, créez un raccourci et activez **Afficher dans la feuille de partage** dans ses détails. Acceptez les URL en entrée. Ajoutez l’action **Ouvrir dans SalonCast** et sélectionnez **Entrée du raccourci** comme adresse. Nommez le raccourci **SalonCast**. Depuis Safari, choisissez **Partager → SalonCast**. Un lien vidéo direct ouvre le choix de lecture et une page web s’ouvre dans le navigateur.

## Qualité et compatibilité

Un fichier MP4 conserve sa qualité d’origine. Pour un flux HLS proposant plusieurs qualités, privilégiez l’adresse de la playlist principale si le site la fournit. Le lecteur du Chromecast peut alors adapter le débit. Le codec, la résolution, le Wi-Fi et le serveur d’origine déterminent le résultat. Cette version ne transcode pas les vidéos.

Une page peut lire sur l’iPhone un flux auquel le Chromecast ne peut pas accéder, notamment avec une URL temporaire expirée, des cookies de session, des restrictions CORS ou un lecteur avec DRM. Les lecteurs qui n’exposent qu’une URL locale `blob:` sans playlist détectable peuvent donner une liste vide. La démonstration sert à distinguer un problème de connexion Cast d’un problème propre à un site.

[SDK Google Cast pour iOS](https://developers.google.com/cast/docs/ios_sender) · [Formats pris en charge par modèle](https://developers.google.com/cast/docs/media)

