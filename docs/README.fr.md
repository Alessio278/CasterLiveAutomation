# CasterLiveAutomation - Français

![CasterLiveAutomation](../assets/branding/CasterLiveAutomation-logo.png)

**Version 1.2**  
**Created by @Alessio278**

[English](../README.md) | [Italiano](README.it.md) | [Español](README.es.md)

CasterLiveAutomation automatise le démarrage et la fermeture de CasterLive DJ sous Windows, grâce à des programmations non chevauchantes et à des séquences d'actions personnalisables. Il s'agit d'un projet indépendant.

## Démarrage/fermeture anticipés et rattrapage

Avec le moteur actif et la configuration enregistrée, **Démarrer en avance** lance la prochaine session disponible en conservant sa fin prévue, uniquement si Caster est fermé. **Fermer en avance** termine une session active vérifiée. Confirmation requise; pas de répétition des événements.

**Rattrapage** règle le délai de reprise (15 minutes par défaut, 1-120; jamais après la fin). Une erreur précédente ne verrouille plus les événements suivants. Si nécessaire, seul le processus identifié par chemin, PID et heure de création est terminé après une demande de fermeture normale, sans répéter SEND. Risque de perte de données non enregistrées; aucun processus externe/non identifié n'est terminé.

## Fonctions

- Plusieurs programmations avec jours récurrents, dates supplémentaires et horaires traversant minuit.
- Actions **OUVRIR, CLIC, ATTENDRE et FERMER**. Séquences par défaut : `OUVRIR -> LOGIN -> STOP x3 -> SEND`, puis `SEND -> NEXT -> FERMER`.
- Boutons configurables, récupération des fenêtres minimisées, refus des clics non sécurisés.
- Interface sombre, quatre langues, zone de notification et diagnostic.
- Premier démarrage **EN PAUSE sans programmation**.

## Dates annuelles

Dans l’éditeur, cochez **Chaque année**, choisissez le jour et le mois, puis cliquez sur **Ajouter**. Pour une date unique, laissez la case décochée et choisissez aussi l’année. Si Noël tombe un samedi et que la même programmation prévoit tous les samedis et le 25 décembre, une seule session démarre. Le 29 février s’applique uniquement aux années bissextiles.

## Mises à jour

La recherche a lieu au démarrage puis toutes les 24 heures, même lorsque la fenêtre est masquée. Dans **Mises à jour**, vous pouvez la désactiver, vérifier immédiatement ou ouvrir la version sur GitHub. Une notification signale toute nouvelle version. L’installation reste manuelle.

## Démarrage

Installez séparément AutoHotkey v2 et CasterLive DJ. Conservez les six fichiers `.ahk` dans le même dossier et exécutez `CasterLiveAutomation.ahk`. Sélectionnez l'application, créez une programmation, configurez les boutons nécessaires, puis choisissez **Reprendre**. Effectuez un essai complet sous surveillance, sans diffusion en cours.

La compilation Windows est expliquée dans [WINDOWS_BUILD.md](WINDOWS_BUILD.md). Aucun exécutable Windows n'a été validé dans cette session. Voir le [README principal](../README.md).

## Sécurité

La session Windows doit être ouverte et le bureau déverrouillé. Le logiciel refuse les clics lorsque la cible ne peut pas être vérifiée. Un voyant vert ne signifie pas que la diffusion est active. Les contrôles automatisés ne remplacent pas un test supervisé avec CasterLive DJ.

Code source MIT; l'interpréteur AutoHotkey dispose de sa propre licence. Ne publiez jamais vos configurations ou journaux personnels. **Created by @Alessio278**.
