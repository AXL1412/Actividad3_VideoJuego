//
//  SceneDelegate.swift
//  Buscaminas
//
//  Este archivo configura la escena principal de la aplicación
//  y lanza el juego de Buscaminas cuando la app se inicia
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        // Crear la ventana principal
        window = UIWindow(windowScene: windowScene)
        
        // Configurar el ViewController del juego como root
        let gameViewController = MinesweeperViewController()
        gameViewController.title = "Buscaminas"
        
        // Opcional: Envolver en un NavigationController si quieres barra de navegación
        // let navigationController = UINavigationController(rootViewController: gameViewController)
        // window?.rootViewController = navigationController
        
        window?.rootViewController = gameViewController
        window?.makeKeyAndVisible()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Llamado cuando la escena se desconecta
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Llamado cuando la escena se vuelve activa
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Llamado cuando la escena está a punto de volverse inactiva
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Llamado cuando la escena entrará en primer plano
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Llamado cuando la escena entra en segundo plano
    }
}
