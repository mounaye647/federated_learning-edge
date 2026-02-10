# Système d'Apprentissage Fédéré avec Kafka et Spark

## Description du Projet

Ce projet implémente une architecture d'apprentissage fédéré distribuée utilisant Apache Kafka pour la messagerie et Apache Spark Streaming pour le traitement de données en temps réel. Le système simule un environnement IoT avec des nœuds de brouillard (fog nodes) qui traitent localement les données de capteurs avant d'agréger les modèles au niveau du cloud.

## Architecture

Le système comprend trois niveaux :

### 1. Niveau Capteurs (Edge)
- **producer_node1.py** : Génère des données de capteurs (température, vibration) et les envoie au topic Kafka `sensor-data-node-1`
- **producer_node2.py** : Génère des données de capteurs similaires et les envoie au topic Kafka `sensor-data-node-2`

### 2. Niveau Brouillard (Fog)
- **fog_node1.py** : Consomme les données du nœud 1, calcule un score d'anomalie local et publie les résultats au topic `model-weights`
  - Formule de score : `0.3 × température + 0.7 × vibration`
- **fog_node2.py** : Consomme les données du nœud 2, calcule un score d'anomalie avec des poids différents
  - Formule de score : `0.4 × température + 0.6 × vibration`

### 3. Niveau Cloud
- **cloud_aggregator.py** : Agrège les modèles des nœuds de brouillard en calculant la moyenne des scores d'anomalie et publie le modèle global au topic `global-model`

## Flux de Données

```
Capteurs (Producers)
    ↓
Kafka Topics (sensor-data-node-*)
    ↓
Nœuds Fog (Spark Streaming)
    ↓
Kafka Topic (model-weights)
    ↓
Agrégateur Cloud (Spark Streaming)
    ↓
Kafka Topic (global-model)
```

## Prérequis

- Apache Kafka (version 2.x ou supérieure)
- Apache Spark (version 3.x ou supérieure)
- Python 3.7+
- Bibliothèques Python :
  - pyspark
  - kafka-python

## Installation

1. Installer Apache Kafka :
```bash
# Télécharger et extraire Kafka
wget https://downloads.apache.org/kafka/3.x.x/kafka_2.13-3.x.x.tgz
tar -xzf kafka_2.13-3.x.x.tgz
cd kafka_2.13-3.x.x
```

2. Installer les dépendances Python :
```bash
pip install pyspark kafka-python
```

## Configuration

### Démarrage de Kafka

1. Démarrer Zookeeper :
```bash
bin/zookeeper-server-start.sh config/zookeeper.properties
```

2. Démarrer le serveur Kafka :
```bash
bin/kafka-server-start.sh config/server.properties
```

3. Créer les topics nécessaires :
```bash
bin/kafka-topics.sh --create --topic sensor-data-node-1 --bootstrap-server localhost:9092 --partitions 1 --replication-factor 1
bin/kafka-topics.sh --create --topic sensor-data-node-2 --bootstrap-server localhost:9092 --partitions 1 --replication-factor 1
bin/kafka-topics.sh --create --topic model-weights --bootstrap-server localhost:9092 --partitions 1 --replication-factor 1
bin/kafka-topics.sh --create --topic global-model --bootstrap-server localhost:9092 --partitions 1 --replication-factor 1
```

## Exécution

### Ordre de Démarrage

1. **Démarrer l'agrégateur Cloud** :
```bash
spark-submit cloud_aggregator.py
```

2. **Démarrer les nœuds Fog** (dans des terminaux séparés) :
```bash
spark-submit fog_node1.py
spark-submit fog_node2.py
```

3. **Démarrer les producteurs de données** (dans des terminaux séparés) :
```bash
python producer_node1.py
python producer_node2.py
```

## Monitoring

Pour surveiller les messages dans un topic :
```bash
bin/kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic global-model --from-beginning
```

## Structure des Données

### Données de Capteurs (Input)
```json
{
  "temperature": 45.2,
  "vibration": 5.3
}
```

### Poids de Modèle Local (Intermediate)
```json
{
  "temperature": 45.2,
  "vibration": 5.3,
  "anomaly_score": 17.27
}
```

### Modèle Global (Output)
```json
{
  "global_score": 16.85
}
```

## Répertoires de Checkpoint

Le système utilise des répertoires de checkpoint pour la tolérance aux pannes :
- `checkpoint-cloud/` : Points de contrôle de l'agrégateur cloud
- `checkpoint-node1/` : Points de contrôle du nœud fog 1
- `checkpoint-node2/` : Points de contrôle du nœud fog 2

## Limitations et Améliorations Futures

### Limitations Actuelles
- Modèle simplifié (score pondéré linéaire)
- Pas de véritable algorithme d'apprentissage machine
- Agrégation basique (moyenne simple)
- Configuration localhost uniquement

### Améliorations Possibles
- Intégration de vrais modèles ML (régression logistique, réseaux de neurones)
- Implémentation de FedAvg (Federated Averaging)
- Ajout de mécanismes de sécurité et de confidentialité différentielle
- Support pour un déploiement distribué
- Dashboard de visualisation en temps réel
- Métriques de performance et monitoring avancé

## Dépannage

### Problème : Les données ne circulent pas
- Vérifier que Kafka est démarré
- Vérifier que tous les topics sont créés
- Vérifier les logs Spark pour les erreurs

### Problème : Erreur de checkpoint
- Supprimer les répertoires de checkpoint et redémarrer
```bash
rm -rf checkpoint-*
```

## Licence

Ce projet est fourni à des fins éducatives et de démonstration.

## Contact

Pour toute question ou suggestion, veuillez ouvrir une issue sur le dépôt du projet.