//
//  SignInView.swift
//  Ordus App code V1
//
//  Created by jensen hancock on 16/9/2025.
//

import SwiftUI

struct SignInView: View {
    @StateObject private var authManager = AuthenticationManager()
    @State private var password = ""
    @State private var phoneNumber = ""
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var showingSignUp = false
    @State private var showForm = false
    @State private var showingAdminLogin = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // TikTok-style Title
                VStack(spacing: 0) {
                    Text("Log in to ORDUS")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.top, 60)
                        .padding(.bottom, 40)
                }
                
                        // Login Options (TikTok style)
                        VStack(spacing: 12) {
                            // Phone/Email/Username Option
                    Button(action: { showForm = true }) {
                        HStack(spacing: 12) {
                            Image(systemName: "person")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.black)
                            
                            Text("Use phone / email / username")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.black)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                        .cornerRadius(12)
                    }
                    
                    // Facebook Option
                    Button(action: { handleFacebookSignIn() }) {
                        HStack(spacing: 12) {
                            // Facebook F logo
                            Text("f")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 20, height: 20)
                                .background(Color.blue)
                                .clipShape(Circle())
                            
                            Text("Continue with Facebook")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.black)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                        .cornerRadius(12)
                    }
                    
                    // Google Option (highlighted with red border like TikTok)
                    Button(action: { handleGoogleSignIn() }) {
                        HStack(spacing: 12) {
                            // Google G logo
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.blue, Color.green, Color.yellow, Color.red],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 20, height: 20)
                                
                                Text("G")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            Text("Continue with Google")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.black)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.red.opacity(0.3), lineWidth: 1.5)
                        )
                        .cornerRadius(12)
                    }
                    
                    // Apple Option
                    Button(action: { handleAppleSignIn() }) {
                        HStack(spacing: 12) {
                            Image(systemName: "applelogo")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.black)
                            
                            Text("Continue with Apple")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.black)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                // Terms Agreement (TikTok style)
                VStack(spacing: 16) {
                    Text("By continuing, you agree to our **Terms of Service** and acknowledge that you have read our **Privacy Policy**.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    
                    // Team Login Link
                    HStack(spacing: 4) {
                        Text("Team")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                        
                        Button("Login") {
                            showingAdminLogin = true
                        }
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.red)
                    }
                }
                .padding(.bottom, 40)
            }
            .background(Color.white)
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showForm) {
            SignInFormView()
        }
        .sheet(isPresented: $showingSignUp) {
            SignUpView()
        }
        .sheet(isPresented: $showingAdminLogin) {
            AdminLoginView()
        }
        .alert("Sign In Error", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func handleFacebookSignIn() {
        // Handle Facebook sign in
        alertMessage = "Facebook sign in not implemented yet"
        showAlert = true
    }
    
    private func handleGoogleSignIn() {
        // Handle Google sign in
        alertMessage = "Google sign in not implemented yet"
        showAlert = true
    }
    
    private func handleAppleSignIn() {
        // Handle Apple sign in
        alertMessage = "Apple sign in not implemented yet"
        showAlert = true
    }
}

// QR Code Sign In View

#Preview {
    SignInView()
}