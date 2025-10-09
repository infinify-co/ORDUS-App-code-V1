//
//  AuthenticationView.swift
//  Ordus App code V1
//
//  Created by jensen hancock on 16/9/2025.
//

import SwiftUI

struct AuthenticationView: View {
    @StateObject private var authManager = AuthenticationManager()
    @State private var showingSignIn = false
    @State private var showingSignUp = false
    @State private var showingAdminLogin = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Top Section - Branding + Buttons stacked together
                VStack(spacing: 24) {
                    OrdusModalHeader(title: "ORDUS.", subtitle: "Welcome to ORDUS")
                        .scaleEffect(1.5) // Make it larger for the main auth screen
                    
                    // Buttons directly below branding
                    VStack(spacing: 16) {
                        Button(action: { showingSignIn = true }) {
                            Text("Sign In")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 60)
                                .background(
                                    LinearGradient(
                                        colors: [Color.blue, Color.blue.opacity(0.8)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .cornerRadius(30)
                                .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        
                        Button(action: { showingSignUp = true }) {
                            Text("Sign Up")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 60)
                                .background(
                                    LinearGradient(
                                        colors: [Color.blue, Color.blue.opacity(0.8)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .cornerRadius(30)
                                .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                    }
                    .padding(.horizontal, 40)
                }
                .padding(.top, 60)
                
                Spacer()
                
                // Bottom Section - Admin Login (horizontal)
                HStack(spacing: 6) {
                    Text("Admin")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Button(action: { showingAdminLogin = true }) {
                        Text("Login")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.blue)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 28)
            }
            .background(Color(uiColor: .systemGray6))
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingSignIn) {
            SignInView()
        }
        .sheet(isPresented: $showingSignUp) {
            SignUpView()
        }
        .sheet(isPresented: $showingAdminLogin) {
            AdminLoginView()
        }
    }
}

struct AdminLoginView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var adminUsername = ""
    @State private var adminPassword = ""
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var showSuccessAlert = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // TikTok-style Title
                VStack(spacing: 0) {
                    Text("Team Login")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.top, 60)
                        .padding(.bottom, 40)
                }
                
                // Admin Login Form
                VStack(spacing: 20) {
                    // Team Username Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Team Username")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primary)
                        
                        TextField("Enter team username", text: $adminUsername)
                            .textFieldStyle(OrdusTextFieldStyle())
                            .autocapitalization(.none)
                    }
                    
                    // Team Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Team Password")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primary)
                        
                        SecureField("Enter team password", text: $adminPassword)
                            .textFieldStyle(OrdusTextFieldStyle())
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                // Admin Login Button
                VStack(spacing: 16) {
                    Button(action: adminLogin) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                        } else {
                            Text("Team Login")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                colors: [Color.red, Color.red.opacity(0.8)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(28)
                        .shadow(color: Color.red.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .disabled(isLoading || adminUsername.isEmpty || adminPassword.isEmpty)
                    .padding(.horizontal, 24)
                    
                    // Team Info
                    VStack(spacing: 8) {
                        Text("Team Access")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.gray)
                        
                        VStack(spacing: 4) {
                            Text("Available credentials:")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.gray)
                            
                            Text("admin / admin123")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            
                            Text("team / team123")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            
                            Text("employee / employee123")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                        .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 40)
            }
            .background(Color.white)
            .navigationBarHidden(true)
        }
        .alert("Team Login Error", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
        .alert("Team Access Granted", isPresented: $showSuccessAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("Welcome to the team dashboard! You now have access to company tools and analytics.")
        }
    }
    
    private func adminLogin() {
        isLoading = true

        Task {
            let success = await authManager.teamLogin(
                username: adminUsername,
                password: adminPassword
            )

            await MainActor.run {
                isLoading = false
                if success {
                    showSuccessAlert = true
                } else {
                    alertMessage = "Invalid team credentials. Please check your username and password."
                    showAlert = true
                }
            }
        }
    }
}

struct SignInFormView: View {
    @StateObject private var authManager = AuthenticationManager()
    @State private var password = ""
    @State private var phoneNumber = ""
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    // Header
                    OrdusModalHeader(title: "ORDUS.", subtitle: "Sign in to continue")
                    
                    // Sign In Form
                    VStack(spacing: 20) {
                        // Phone Number Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Phone Number")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                            
                            TextField("Enter your phone number", text: $phoneNumber)
                                .textFieldStyle(OrdusTextFieldStyle())
                                .keyboardType(.phonePad)
                        }
                        
                        // Password Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                            
                            SecureField("Enter your password", text: $password)
                                .textFieldStyle(OrdusTextFieldStyle())
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Sign In Button
                    Button(action: signIn) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Text("Sign In")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                colors: [Color.blue, Color.blue.opacity(0.8)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(28)
                        .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .disabled(isLoading || password.isEmpty || phoneNumber.isEmpty)
                    .padding(.horizontal, 24)
                    
                    Spacer(minLength: 40)
                }
            }
            .background(Color(uiColor: .systemGray6))
            .navigationTitle("Sign In")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .alert("Sign In Error", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func signIn() {
        isLoading = true
        
        Task {
            let success = await authManager.signIn(password: password, phoneNumber: phoneNumber)
            
            await MainActor.run {
                isLoading = false
                if !success {
                    alertMessage = "Invalid credentials. Please check your password and phone number."
                    showAlert = true
                } else {
                    dismiss()
                }
            }
        }
    }
}


struct OrdusTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.black.opacity(0.06), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    AuthenticationView()
}