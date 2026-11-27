<?php
/**
 * Configuration de la connexion à la base de données
 * Fichier : config.php
 */

function getDB() {
    // Paramètres de connexion
    $host = 'localhost';        // Hôte de la base de données
    $dbname = 'mk';             // Nom de votre base de données
    $username = 'root';         // Utilisateur MySQL (par défaut 'root' sur WAMP)
    $password = '';             // Mot de passe (vide par défaut sur WAMP)
    
    try {
        // Créer une nouvelle connexion PDO
        $pdo = new PDO(
            "mysql:host=$host;dbname=$dbname;charset=utf8mb4",
            $username,
            $password,
            [
                // Mode d'erreur : exceptions
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                
                // Mode de récupération par défaut : tableau associatif
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                
                // Désactiver l'émulation des requêtes préparées
                PDO::ATTR_EMULATE_PREPARES => false
            ]
        );
        
        return $pdo;
        
    } catch (PDOException $e) {
        // En cas d'erreur, afficher un message et arrêter le script
        error_log("Erreur de connexion à la base de données : " . $e->getMessage());
        die("Erreur de connexion à la base de données. Veuillez vérifier votre configuration.");
    }
}
?>
