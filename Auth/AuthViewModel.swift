//
//  AuthViewModel.swift
//  Login_sample
//
//  Created by a2lab on 2026/02/14.
//
import Foundation
import FirebaseAuth
import Combine
import SwiftUI
import FirebaseFirestore

class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var errorMessage = ""
    @Published var isLoggedIn = false // ログイン状態管理
    @Published var isLoading = false
    @Published var streakDays: Int = 0
    @Published var level: Int = 1

    // ログイン処理
    func login() {
        isLoading = true
        errorMessage = ""
        
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            self.isLoading = false
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }
            // 成功時
            print("ログイン成功: \(result?.user.uid ?? "")")
            self.isLoggedIn = true
        }
    }

    // 新規登録処理（必要な場合）
    func signUp() {
        isLoading = true
        errorMessage = ""
        //Authenticationにユーザ作成
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            self.isLoading = false
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }
            //ユーザ情報の取得に成功したか確認
            guard let user=result?.user else{
                self.isLoading=false
                self.errorMessage="ユーザー情報の取得に失敗しました。"
                return
            }
            // 2. Firestoreに保存するデータの準備
            let db = Firestore.firestore()
            let userData: [String: Any] = [
                "uid": user.uid,
                "email": user.email ?? "",
                "streakDays": 0,    // 連続日数（初期値）
                "level": 1,         // レベル（初期値）
                "createdAt": FieldValue.serverTimestamp()
            ]
            // 成功時
            db.collection("users").document(user.uid).setData(userData) { error in
                self.isLoading = false // 処理が終わったのでローディングを消す
                
                if let error = error {
                    // Firestoreへの保存に失敗した場合
                    self.errorMessage = "データベースへの保存に失敗しました: \(error.localizedDescription)"
                    return
                }
                // 全て成功したらログイン状態をtrueにする
                print("登録およびFirestoreへの保存成功: \(user.uid)")
                self.isLoggedIn = true
            }
        }
    }
    
    // ログアウト処理
    func signOut() {
        do {
            try Auth.auth().signOut()
            isLoggedIn = false
            email = ""
            password = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    func fetchUserData(){
        // 現在ログインしているユーザーのUIDを取得
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let db = Firestore.firestore()
        
        // "users" コレクションの中から、自分のUIDのドキュメントを取得
        db.collection("users").document(uid).getDocument { document, error in
            if let document = document, document.exists {
                // データが存在すれば、辞書型(Dictionary)として取り出す
                let data = document.data()
                
                // Firestoreから取得した値を @Published 変数にセットする
                // （オプショナルなので、取得できなかった場合は 0 や 1 を入れます）
                DispatchQueue.main.async {
                    self.streakDays = data?["streakDays"] as? Int ?? 0
                    self.level = data?["level"] as? Int ?? 1
                }
            } else {
                print("ユーザードキュメントが見つかりません: \(error?.localizedDescription ?? "不明なエラー")")
            }
        }
    }
}

