#!/bin/bash

# Test complet de l'architecture Edge-Fog-Cloud
# Script de démarrage et test

echo "🚀 PROJET IRRIGATION INTELLIGENTE - MAURITANIE"
echo "================================================"
echo ""
echo "Architecture: Edge → Fog → Cloud"
echo ""

# Vérifier que Kafka est actif
echo "1️⃣  Vérification de Kafka..."
if docker ps | grep -q kafka; then
    echo "   ✅ Kafka est actif"
else
    echo "   ❌ Kafka n'est pas actif"
    echo "   💡 Lancez: docker-compose up -d"
    exit 1
fi

# Vérifier les modèles Edge
echo ""
echo "2️⃣  Vérification des modèles Edge..."
if [ -d "/home/claude/models" ]; then
    MODEL_COUNT=$(ls /home/claude/models/*.pkl 2>/dev/null | wc -l)
    if [ "$MODEL_COUNT" -eq 3 ]; then
        echo "   ✅ 3 modèles Edge trouvés"
        ls -lh /home/claude/models/
    else
        echo "   ⚠️  Modèles incomplets ($MODEL_COUNT/3)"
        echo "   💡 Lancez: python edge_model.py"
    fi
else
    echo "   ❌ Dossier models/ inexistant"
    echo "   💡 Lancez: python edge_model.py"
    exit 1
fi

echo ""
echo "3️⃣  Architecture déployée:"
echo ""
echo "   🌐 Edge Nodes (IoT)"
echo "   └─> Collecte données capteurs"
echo "   └─> Prédiction locale ML"
echo "   └─> Envoi vers Kafka"
echo ""
echo "   🌫️  Fog Computing"
echo "   └─> Agrégation régionale"
echo "   └─> Détection alertes"
echo "   └─> Spark Streaming"
echo ""
echo "   ☁️  Cloud (À venir)"
echo "   └─> Federated Learning"
echo "   └─> Stockage long terme"
echo "   └─> Analyses macro"
echo ""

echo "================================================"
echo ""
echo "📝 INSTRUCTIONS DE TEST:"
echo ""
echo "Terminal 1 - Fog Computing (Spark):"
echo "   python fog_processor.py"
echo ""
echo "Terminal 2 - Edge Nodes (Producer):"
echo "   python producer_edge.py"
echo ""
echo "================================================"