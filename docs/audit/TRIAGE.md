# EtherShield — Triage des résultats Slither

## 1. Objectif et méthodologie

Ce document présente la classification des résultats Slither obtenus sur les contrats du projet EtherShield.

L'analyse porte sur six contrats vulnérables et leurs six versions corrigées.

**Environnement :**
- Solidity 0.8.39 (compilateur observé)
- Foundry / Forge
- Slither — 102 détecteurs
- OpenZeppelin Contracts v5.4.0

Les findings sont analysés à partir du code Solidity et des tests Forge.

Ils sont classés en quatre catégories :

- **Confirmé :** vulnérabilité démontrée par un test ou une revue du code.
- **Faux positif dans le contexte étudié :** comportement attendu signalé comme potentiellement dangereux, mais sans exploitation identifiée dans le scénario.
- **Risque résiduel :** limitation de sécurité qui subsiste après correction.
- **Information / optimisation :** remarque technique sans exploitation démontrée.

Les sorties complètes de Slither sont conservées dans `docs/audit/`.

## 2. Synthèse des résultats

| Vulnérabilité | Contrat vulnérable | Contrat corrigé |
|---|---:|---:|
| Reentrancy | 3 | 2 |
| Access Control | 2 | 1 |
| tx.origin | 3 | 2 |
| Signature Replay | 4 | 6 |
| Front-running / MEV | 3 | 4 |
| Denial of Service | 5 | 3 |
| **Total** | **20** | **18** |

Les analyses présentent 38 occurrences de findings, qui ne correspondent pas nécessairement à 38 vulnérabilités.

Le nombre de résultats peut augmenter après une correction, notamment lorsqu'une bibliothèque ou une nouvelle vérification est introduite. La sécurité est évaluée à partir de la nature des findings et des tests, et non de leur nombre.

## 3. Vulnérabilités confirmées

| Vulnérabilité | Détection Slither | Preuve Forge | Correction |
|---|---|---|---|
| Reentrancy | `reentrancy-eth` | `test_ReentrancyDrainsVault` | Checks-Effects-Interactions |
| Access Control | Non détectée directement | `test_UnauthorizedOwnershipTakeover` | `onlyOwner` |
| tx.origin | `tx-origin` | `test_TxOriginAuthorizationBypass` | `msg.sender` |
| Signature Replay | Non détectée directement | `test_SignatureReplayAttack` | Nonce, deadline, séparation de domaine |
| Front-running | Non détectée directement | `test_AttackerWinsWhenFirst` | Commit-Reveal |
| Denial of Service | `calls-loop` | `test_RevertingRecipientBlocksDistribution` | Pull Payment |

### Reentrancy

Dans `VulnerableVault`, le transfert d'ETH est effectué avant la mise à jour du solde. Slither détecte `reentrancy-eth`, et le test démontre l'exploitation.

`SecureVault` applique Checks-Effects-Interactions. Le finding `reentrancy-eth` disparaît et les tests de protection réussissent.

### Access Control

La fonction `changeOwner()` de `VulnerableAccessControl` permet une prise de contrôle non autorisée. Cette faille est confirmée par les tests, même si Slither ne détecte pas directement l'absence d'autorisation.

La version corrigée utilise `onlyOwner` et vérifie l'adresse du nouveau propriétaire.

### tx.origin

Slither identifie l'utilisation de `tx.origin` pour l'autorisation dans le contrat vulnérable.

La correction utilise `msg.sender`. Le scénario d'attaque est bloqué dans les tests de la version sécurisée.

### Signature Replay

`VulnerableSignatureReplay` permet de réutiliser une signature valide pour plusieurs paiements.

Le contrat corrigé ajoute un nonce, une date d'expiration et une séparation de domaine fondée sur le Chain ID et l'adresse du contrat.

OpenZeppelin `ECDSA.tryRecover()` permet également de rejeter les signatures non canoniques.

Le rejeu et le rejet des signatures non canoniques sont validés par les tests Forge.

### Front-running / MEV

Les tests de `VulnerableFrontRunning` montrent que l'ordre d'exécution détermine le bénéficiaire de la récompense.

`SecureFrontRunning` utilise Commit-Reveal pour empêcher la copie directe de l'engagement d'un autre participant.

Les tests simulent l'ordonnancement des appels, sans reproduire un mempool compétitif réel.

### Denial of Service

Slither détecte `calls-loop` dans `VulnerableDoS`. Le test confirme qu'un destinataire refusant un transfert bloque toute la distribution.

`SecureDoS` utilise Pull Payment. Chaque destinataire retire ses fonds indépendamment des autres.

## 4. Classification des autres findings

| Détecteur | Classification | Justification |
|---|---|---|
| `arbitrary-send-eth` | Faux positif contextuel / alerte à examiner | Le transfert est attendu lorsqu'il respecte la logique de récompense ou une signature valide. |
| `low-level-calls` | Information contextuelle | Les appels externes nécessitent une revue. Leur succès est vérifié dans les versions corrigées concernées. |
| `unused-return` | Sans impact identifié | `SecureSignatureReplay` vérifie le signataire récupéré et le code d'erreur ECDSA. |
| `timestamp` | Risque résiduel | Les délais dépendent de l'horodatage des blocs. |
| `assembly` | Information | L'assembleur détecté appartient à OpenZeppelin ECDSA. |
| `solc-version` | Avertissement technique | Le pragma autorise plusieurs versions ; les tests ont utilisé Solidity 0.8.39. |
| `immutable-states` | Optimisation | Certaines variables pourraient être déclarées `immutable`. |
| `cache-array-length` | Optimisation du gas | La longueur d'un tableau est relue dans une boucle. |
| `missing-zero-check` | Défaut de validation | Certains paramètres d'adresse ne sont pas contrôlés dans les contrats vulnérables. |

**Cas particuliers :**

- `arbitrary-send-eth` sur `SecureSignatureReplay` ne démontre pas une faille d'autorisation dans le scénario testé : le destinataire et le montant sont inclus dans la signature vérifiée.
- `low-level-calls` sur `SecureVault` correspond au transfert ETH prévu. Le solde est mis à jour avant l'appel.
- `missing-zero-check` sur `VulnerableAccessControl` constitue un défaut de validation réel, distinct de l'absence de contrôle d'accès.
- Les alertes provenant d'OpenZeppelin ne sont pas assimilées automatiquement à des vulnérabilités du code métier.

Les findings ne sont pas supprimés des rapports Slither. Leur classification repose sur leur contexte et les preuves disponibles.

## 5. Limites résiduelles

Les corrections bloquent les scénarios d'exploitation testés, mais certaines limites subsistent :

- **Front-running :** le premier participant qui révèle une réponse valide gagne. Commit-Reveal ne supprime pas tous les risques liés à l'ordre des révélations.
- **DoS :** `SecureDoS.distribute()` conserve une boucle dont le coût en gas augmente avec le nombre de destinataires.
- **Signature Replay :** les protections intercontrat et interchaîne figurent dans le message signé, mais ne disposent pas encore de tests explicites dédiés.
- **Solidity :** les avertissements `solc-version` concernent la plage autorisée par les pragmas et doivent être distingués de la version réellement utilisée.

## 6. Validation et conclusion

La dernière validation complète sur `main` a donné :

| Vérification | Résultat |
|---|---|
| Tests Forge | 35 réussis, 0 échec |
| Suites de tests | 14 |
| Tests fuzz SecureVault | 2 réussis |
| Invariants SecureVault | 3 réussis |
| Appels d'invariants | 128 000 |
| Tests SecureSignatureReplay | 7 réussis |

L'audit combine l'analyse Slither, la revue du code et les tests Forge.

Les six vulnérabilités étudiées sont démontrées par les tests du laboratoire. Les corrections bloquent les scénarios correspondants.

Les autres findings sont classés selon leur impact et leur contexte. Les limites résiduelles sont conservées pour le rapport d'audit final.

Ces résultats valident les scénarios étudiés, sans garantir l'absence de toute autre vulnérabilité.