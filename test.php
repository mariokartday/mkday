<?php
try {
    $pdo = new PDO(
        "mysql:host=localhost;dbname=mk;charset=utf8mb4",
        "root",
        "",
    );
    echo "✅ Connexion réussie !";
} catch (PDOException $e) {
    echo "❌ Erreur : " . $e->getMessage();
}
?>
