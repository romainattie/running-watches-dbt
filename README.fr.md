# Deux montres de course, une seule table propre

*[English version](README.md)*

Un coureur change de montre en pleine saison. La nouvelle écrit la même sortie autrement.
Ce petit projet dbt réunit les deux exports dans une seule table : l’historique continue comme si de rien n’était.

## La même sortie, écrite par chaque montre

| | Garmin | Suunto | Dans la table finale |
|---|---|---|---|
| Sport | `running` | `Run` | `running` |
| Cadence | 170 (les deux pieds) | 85 (un seul pied) | 170 pas/min |
| Foulée | 104.0 (cm) | 1.04 (m) | 1,04 m |
| Zones cardiaques | cinq champs | une liste | cinq colonnes, en secondes |
| Date | `2026-04-02 18:00:00` | `2026-04-02T18:00:00` | un seul format |

Mélangées sans précaution, la cadence est divisée par deux le jour du changement.

## Comment ça marche

```mermaid
flowchart LR
    G[Export Garmin] --> SG[stg_garmin__activities]
    S[Export Suunto] --> SS[stg_suunto__workouts]
    SG --> U[int_activities_unioned]
    SS --> U
    T[activity_types<br/>vocabulaire commun] --> F
    U --> F[fct_activities<br/>une ligne par séance]
    F --> W[running_weekly<br/>une ligne par semaine]
```

- **Staging** traduit chaque montre : noms, types et unités. Rien d’autre.
- **Intermediate** les empile. Une troisième montre, c’est un modèle de staging, une ligne ici et ses noms de sport dans le seed.
- **Marts** répond aux questions : quelle distance, quelle allure, quelle part de facile, semaine après semaine.

## Trois choix à expliquer

1. **Les deux modèles de staging signent le même contrat.** Mêmes colonnes, mêmes types. Si l’un dévie, le calcul s’arrête là.
2. **Un sport inconnu fait échouer un test.** Il ne disparaît pas en silence dans une jointure.
3. **L’allure de la semaine, c’est le temps total divisé par la distance totale.** La moyenne des allures donnerait autant de
   poids à 1 km d’échauffement qu’à une sortie longue. Un test unitaire protège cette règle.

Un autre test vérifie que chaque séance des fichiers bruts arrive dans la table finale.

## Le lancer

Il faut [uv](https://docs.astral.sh/uv/). Ni compte, ni serveur de base de données : tout tourne sur ton ordinateur avec DuckDB.

```bash
git clone https://github.com/romainattie/running-watches-dbt.git
cd running-watches-dbt
uv sync
uv run dbt build
uv run dbt show --select running_weekly --limit 30
```

## Les données

Le coureur est inventé. `scripts/generate_data.py` crée les séances avec une graine fixe, et le contrôle automatique vérifie
qu’il produit toujours les mêmes fichiers. Les formats sont simplifiés à partir des vrais exports (celui de Suunto passe par
intervals.icu).

L’idée vient de Tempo, mon appli de suivi sportif, l’un des projets présentés sur [datavibe.cloud](https://datavibe.cloud).
Projet sans lien avec Garmin ni Suunto.
