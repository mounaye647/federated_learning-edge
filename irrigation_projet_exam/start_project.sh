#!/bin/bash

# Script de démarrage rapide - Irrigation Intelligente Mauritanie
# Ce script lance automatiquement toutes les étapes du projet

echo "🌱 =========================================="
echo "   IRRIGATION INTELLIGENTE - MAURITANIE"
echo "   Projet Edge-Fog-Cloud + Federated Learning"
echo "=========================================="
echo ""

# Fonction pour afficher les messages de statut
status_msg() {
    echo ""
    echo "➡️  $1"
    echo "   ----------------------------------------"
}

# Fonction pour vérifier le succès d'une commande
check_status() {
    if [ $? -eq 0 ]; then
        echo "   ✅ Succès"
    else
        echo "   ❌ Erreur"
        exit 1
    fi
}

# Étape 1: Vérifier l'environnement
status_msg "ÉTAPE 1: Vérification de l'environnement"

if ! command -v python &> /dev/null; then
    echo "   ❌ Python n'est pas installé"
    exit 1
fi

PYTHON_VERSION=$(python --version | cut -d' ' -f2 | cut -d'.' -f1,2)
echo "   Python version: $PYTHON_VERSION"

# Étape 2: Installer les dépendances
status_msg "ÉTAPE 2: Installation des dépendances Python"
echo "   (Cela peut prendre quelques minutes...)"

pip install -q -r requirements.txt
check_status

# Étape 3: Entraîner les modèles Edge
status_msg "ÉTAPE 3: Entraînement des modèles Edge (par zone)"

python edge_model.py
check_status

# Étape 4: Federated Learning
status_msg "ÉTAPE 4: Federated Learning (FedAvg)"

python federated_learning.py
check_status

# Étape 5: Afficher le résumé
status_msg "RÉSUMÉ DU PROJET"

echo "   📊 Architecture déployée:"
echo ""
echo "      🌐 Edge Computing"
echo "         ├─ 3 modèles locaux entraînés"
echo "         ├─ Zones: Rosso, Kaedi, Boghé"
echo "         └─ Prédiction en temps réel"
echo ""
echo "      🌫️  Fog Computing"
echo "         ├─ Kafka + Spark Streaming"
echo "         ├─ Agrégation régionale"
echo "         └─ Détection d'alertes"
echo ""
echo "      ☁️  Cloud Computing"
echo "         ├─ Federated Learning (FedAvg)"
echo "         ├─ Modèle global robuste"
echo "         └─ Confidentialité préservée"
echo ""

status_msg "✅ PROJET INITIALISÉ AVEC SUCCÈS !"

echo ""
echo "📌 PROCHAINES ÉTAPES:"
echo ""
echo "   1️⃣  Lancer le Dashboard:"
echo "      streamlit run dashboard.py"
echo ""
echo "   2️⃣  (Optionnel) Tester Edge-Fog en temps réel:"
echo "      Terminal 1: python fog_processor.py"
echo "      Terminal 2: python producer_edge.py"
echo ""
echo "   3️⃣  Consulter la documentation:"
echo "      cat README.md"
echo ""
echo "=========================================="
echo "   🌱 Bonne chance avec votre projet !"
echo "=========================================="
echo ""