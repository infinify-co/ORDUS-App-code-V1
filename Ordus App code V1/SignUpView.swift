//
//  SignUpView.swift
//  Ordus App code V1
//
//  Created by jensen hancock on 16/9/2025.
//

import SwiftUI

struct SignUpView: View {
    @StateObject private var authManager = AuthenticationManager()
    @State private var name = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var phoneNumber = ""
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var agreeToTerms = false
    @State private var showQRCode = false
    @State private var showForm = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // TikTok-style Title
                VStack(spacing: 0) {
                    Text("Sign up to ORDUS")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.top, 60)
                        .padding(.bottom, 40)
                }
                
                // Login Options (TikTok style)
                VStack(spacing: 12) {
                    // QR Code Option
                    Button(action: { showQRCode = true }) {
                        HStack(spacing: 12) {
                            Image(systemName: "qrcode")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.black)
                            
                            Text("Use QR code")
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
                    Button(action: { handleFacebookSignUp() }) {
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
                    Button(action: { handleGoogleSignUp() }) {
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
                    Button(action: { handleAppleSignUp() }) {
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
                    Text("By continuing with an account located in **Australia**, you agree to our **Terms of Service** and acknowledge that you have read our **Privacy Policy**.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    
                    // Sign In Link (TikTok style)
                    HStack(spacing: 4) {
                        Text("Already have an account?")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                        
                        Button("Sign in") {
                            dismiss()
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
        .sheet(isPresented: $showQRCode) {
            QRCodeSignUpView()
        }
        .sheet(isPresented: $showForm) {
            SignUpFormView()
        }
        .alert("Sign Up Error", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func handleFacebookSignUp() {
        // Handle Facebook sign up
        alertMessage = "Facebook sign up not implemented yet"
        showAlert = true
    }
    
    private func handleGoogleSignUp() {
        // Handle Google sign up
        alertMessage = "Google sign up not implemented yet"
        showAlert = true
    }
    
    private func handleAppleSignUp() {
        // Handle Apple sign up
        alertMessage = "Apple sign up not implemented yet"
        showAlert = true
    }
}

// QR Code Sign Up View
struct QRCodeSignUpView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 16) {
                    Text("QR Code Sign Up")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Scan the QR code with your camera to sign up")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 40)
                
                // QR Code Placeholder
                VStack(spacing: 20) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.1))
                        .frame(width: 200, height: 200)
                        .overlay(
                            VStack(spacing: 12) {
                                Image(systemName: "qrcode")
                                    .font(.system(size: 48))
                                    .foregroundColor(.gray)
                                
                                Text("QR Code")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.gray)
                            }
                        )
                    
                    Text("QR code functionality coming soon")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
            }
            .padding(.horizontal, 24)
            .background(Color.white)
            .navigationTitle("QR Code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// Enhanced Sign Up Form View
struct SignUpFormView: View {
    @StateObject private var authManager = AuthenticationManager()
    @State private var name = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var phoneNumber = ""
    @State private var email = ""
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var agreeToTerms = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 16) {
                        Text("Sign up to ORDUS")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                        
                        Text("Create your account with email or phone")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 40)
                    
                    // Sign Up Form
                    VStack(spacing: 20) {
                        // Email Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                            
                            TextField("Enter your email", text: $email)
                                .textFieldStyle(OrdusTextFieldStyle())
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                        }
                        
                        // Phone Number Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Phone Number")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                            
                            TextField("Enter your phone number", text: $phoneNumber)
                                .textFieldStyle(OrdusTextFieldStyle())
                                .keyboardType(.phonePad)
                        }
                        
                        // Name Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Full Name")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                            
                            TextField("Enter your full name", text: $name)
                                .textFieldStyle(OrdusTextFieldStyle())
                        }
                        
                        // Password Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                            
                            SecureField("Create a password", text: $password)
                                .textFieldStyle(OrdusTextFieldStyle())
                        }
                        
                        // Confirm Password Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Confirm Password")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                            
                            SecureField("Confirm your password", text: $confirmPassword)
                                .textFieldStyle(OrdusTextFieldStyle())
                        }
                        
                        // Password Requirements
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Password must be at least 6 characters long")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Terms Agreement
                    HStack(alignment: .top, spacing: 12) {
                        Button(action: { agreeToTerms.toggle() }) {
                            Image(systemName: agreeToTerms ? "checkmark.square.fill" : "square")
                                .foregroundColor(agreeToTerms ? .red : .gray)
                                .font(.system(size: 16))
                        }
                        
                        Text("I agree to the **Terms of Service** and acknowledge that I have read the **Privacy Policy**")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(.horizontal, 24)
                    
                    // Sign Up Button
                    Button(action: signUp) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Text("Sign Up")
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
                    .disabled(isLoading || !isFormValid)
                    .padding(.horizontal, 24)
                    
                    Spacer(minLength: 40)
                }
            }
            .background(Color.white)
            .navigationTitle("Sign Up")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .alert("Sign Up Error", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private var isFormValid: Bool {
        (!email.isEmpty || !phoneNumber.isEmpty) &&
        !name.isEmpty &&
        !password.isEmpty &&
        !confirmPassword.isEmpty &&
        password == confirmPassword &&
        password.count >= 6 &&
        agreeToTerms
    }
    
    private func signUp() {
        isLoading = true
        
        Task {
            let success = await authManager.signUp(
                password: password,
                confirmPassword: confirmPassword,
                name: name,
                phoneNumber: phoneNumber.isEmpty ? email : phoneNumber
            )
            
            await MainActor.run {
                isLoading = false
                if success {
                    dismiss()
                } else {
                    if password != confirmPassword {
                        alertMessage = "Passwords do not match. Please try again."
                    } else if password.count < 6 {
                        alertMessage = "Password must be at least 6 characters long."
                    } else if email.isEmpty && phoneNumber.isEmpty {
                        alertMessage = "Please enter either an email or phone number."
                    } else {
                        alertMessage = "Failed to create account. Please try again."
                    }
                    showAlert = true
                }
            }
        }
    }
}

#Preview {
    SignUpView()
}