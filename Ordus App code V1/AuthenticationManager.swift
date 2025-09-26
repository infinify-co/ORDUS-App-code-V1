//
//  AuthenticationManager.swift
//  Ordus App code V1
//
//  Created by jensen hancock on 16/9/2025.
//

import Foundation
import SwiftUI

class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    
    init() {
        // Check if user is already logged in
        checkAuthenticationStatus()
    }
    
    func signIn(password: String, phoneNumber: String) async -> Bool {
        // Simulate API call delay
        try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        // Mock authentication - replace with real API call
        if password == "password" && !phoneNumber.isEmpty {
            let user = User(name: "John Doe", phoneNumber: phoneNumber)
            await MainActor.run {
                self.currentUser = user
                self.isAuthenticated = true
                self.saveAuthenticationStatus()
            }
            return true
        }
        return false
    }
    
    func signUp(password: String, confirmPassword: String, name: String, phoneNumber: String) async -> Bool {
        // Simulate API call delay
        try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        // Mock validation
        guard password == confirmPassword else { return false }
        guard password.count >= 6 else { return false }
        guard !phoneNumber.isEmpty else { return false }
        
        // Mock successful signup
        let user = User(name: name, phoneNumber: phoneNumber)
        await MainActor.run {
            self.currentUser = user
            self.isAuthenticated = true
            self.saveAuthenticationStatus()
        }
        return true
    }
    
    func signOut() {
        currentUser = nil
        isAuthenticated = false
        UserDefaults.standard.removeObject(forKey: "isAuthenticated")
        UserDefaults.standard.removeObject(forKey: "userName")
        UserDefaults.standard.removeObject(forKey: "userPhoneNumber")
    }
    
    private func checkAuthenticationStatus() {
        let isAuthenticated = UserDefaults.standard.bool(forKey: "isAuthenticated")
        let name = UserDefaults.standard.string(forKey: "userName") ?? ""
        let phoneNumber = UserDefaults.standard.string(forKey: "userPhoneNumber") ?? ""
        
        if isAuthenticated && !phoneNumber.isEmpty {
            self.isAuthenticated = true
            self.currentUser = User(name: name, phoneNumber: phoneNumber)
        }
    }
    
    private func saveAuthenticationStatus() {
        UserDefaults.standard.set(true, forKey: "isAuthenticated")
        UserDefaults.standard.set(currentUser?.name, forKey: "userName")
        UserDefaults.standard.set(currentUser?.phoneNumber, forKey: "userPhoneNumber")
    }
}

struct User {
    let name: String
    let phoneNumber: String
}