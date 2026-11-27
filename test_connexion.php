<?php
require_once 'config.php';

echo "<h1>Test de connexion à la base de données</h1>";

try {
    $pdo = getDB();
    echo "<p style='color: green;'>✅ Connexion réussie à la base de données !</p>";
    
    // Tester une requête simple
    $stmt = $pdo->query("SELECT DATABASE() as db_name");
    $result = $stmt->fetch();
    echo "<p>Base de données active : <strong>" . $result['db_name'] . "</strong></p>";
    
    // Compter les participants
    $stmt = $pdo->query("SELECT COUNT(*) as total FROM participants");
    $result = $stmt->fetch();
    echo "<p>Nombre de participants : <strong>" . $result['total'] . "</strong></p>";
    
    // Compter les éditions
    $stmt = $pdo->query("SELECT COUNT(*) as total FROM editions");
    $result = $stmt->fetch();
    echo "<p>Nombre d'éditions : <strong>" . $result['total'] . "</strong></p>";
    
    // Compter les participations
    $stmt = $pdo->query("SELECT COUNT(*) as total FROM participations");
    $result = $stmt->fetch();
    echo "<p>Nombre de participations : <strong>" . $result['total'] . "</strong></p>";
    
    echo "<hr>";
    echo "<p style='color: green;'><strong>✅✅✅ Tout fonctionne parfaitement !</strong></p>";
    
} catch (Exception $e) {
    echo "<p style='color: red;'>❌ Erreur : " . $e->getMessage() . "</p>";
}
?>
