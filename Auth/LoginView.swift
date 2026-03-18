//
//  Untitled.swift
//  Login_sample
//
//  Created by a2lab on 2026/02/14.
//

import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()
    @State private var isSignUpMode=false
    var body: some View {
        // ログイン状態によって画面を切り替え
        if viewModel.isLoggedIn {
            HomeView(viewModel: viewModel)
        } else {
            loginScreen
        }
    }
    
    // ログイン画面のUI定義
    var loginScreen: some View {
        ZStack {
            Color.gray.opacity(0.1).ignoresSafeArea() // 背景色
            
            VStack(spacing: 20) {
                Text(isSignUpMode ? "ようこそ(新規登録)" : "ようこそ")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.bottom, 20)
                
                // メールアドレス入力
                TextField("メールアドレス", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                    .shadow(radius: 2)
                
                // パスワード入力
                SecureField("パスワード", text: $viewModel.password)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                    .shadow(radius: 2)
                
                // エラーメッセージ表示
                if !viewModel.errorMessage.isEmpty {
                    Text(viewModel.errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }
                
                // ログインボタン
                Button(action: {
                    viewModel.login()
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text(isSignUpMode ? "新規登録する" : "ログイン")
                            .fontWeight(.bold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(isSignUpMode ? Color.green : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
                .disabled(viewModel.email.isEmpty || viewModel.password.isEmpty)
                
                // 新規登録ボタン(オプション)
                Button(action:{
                    withAnimation(.easeInOut){
                        isSignUpMode.toggle()
                        viewModel.errorMessage=""
                    }
                }){
                    Text(isSignUpMode ? "アカウントをお持ちでない方はこちら" : "アカウントをお持ちでない方はこちら")
                }
                .foregroundColor(.blue)
                .font(.footnote)
                Button(action:{
                    viewModel.isLoggedIn=true
                }){
                    Text("ダミーで入る。")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray) //テスト用なのでグレーにしています
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.top, 10)
            }
            .padding()
        }
    }
}

// ログイン後の遷移先（ここに友達のMapViewを組み込む）
struct HomeView: View {
    @ObservedObject var viewModel: AuthViewModel
    @State private var survey = Survey()
    @State private var didCompleteSurvey = false
    var body: some View {
        VStack(spacing: 0) {
            // 画面上部に小さくログアウトボタンを配置しておく
            HStack {
                VStack(alignment: .leading){
                    Text("Streak日数 : ")
                    .font(.headline)
                    .fontWeight(.bold)
                    Text("レベル: \(viewModel.level)")
                    .font(.caption)
                    .foregroundColor(.gray)
                }
                .padding(.leading, 16)
                .padding(.top, 8)
                Spacer()
                Button("ログアウト") {
                    viewModel.signOut()
                }
                .font(.footnote)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.red.opacity(0.8))
                .foregroundColor(.white)
                .cornerRadius(8)
                .padding(.trailing, 16)
                .padding(.top, 8)
            }
            .background(Color(.systemBackground))
            .zIndex(1) // マップの上にボタンが来るようにする
            
            if didCompleteSurvey {
                MapView()
            } else {
                SurveyView(survey: $survey) {
                    didCompleteSurvey = true
                }
            }
            // ここで友達の作ったマップ画面を呼び出す！
            //MapView()
        }
        //追加 firebaseからデータ取得
        .onAppear {
                    viewModel.fetchUserData()
        }
    }
}

#Preview {
    LoginView()
}
