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
    @Published var isTeamMember = false
    @Published var teamMode: TeamMode?
    
    init() {
        // Check if user is already logged in
        checkAuthenticationStatus()
    }
    
    enum TeamMode: String {
        case internalTeam = "Internal Team"
        case affiliates = "Affiliates"
    }
    
    func selectTeamMode(_ mode: TeamMode) {
        self.teamMode = mode
        UserDefaults.standard.set(mode.rawValue, forKey: "teamMode")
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
    
    func teamLogin(username: String, password: String, phoneNumber: String) async -> Bool {
        // Simulate API call delay
        try? await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 second delay
        
        // Mock team authentication - replace with real API call
        if (username.lowercased() == "admin" && password == "admin123") ||
           (username.lowercased() == "team" && password == "team123") ||
           (username.lowercased() == "employee" && password == "employee123") {
            
            let user = User(name: username.capitalized, phoneNumber: phoneNumber)
            await MainActor.run {
                self.currentUser = user
                self.isAuthenticated = true
                self.isTeamMember = true
                self.teamMode = nil // Reset team mode so they can select again
                self.saveAuthenticationStatus()
            }
            return true
        }
        return false
    }
    
    func signOut() {
        currentUser = nil
        isAuthenticated = false
        isTeamMember = false
        teamMode = nil
        UserDefaults.standard.removeObject(forKey: "isAuthenticated")
        UserDefaults.standard.removeObject(forKey: "userName")
        UserDefaults.standard.removeObject(forKey: "userPhoneNumber")
        UserDefaults.standard.removeObject(forKey: "isTeamMember")
        UserDefaults.standard.removeObject(forKey: "teamMode")
    }
    
    private func checkAuthenticationStatus() {
        let isAuthenticated = UserDefaults.standard.bool(forKey: "isAuthenticated")
        let name = UserDefaults.standard.string(forKey: "userName") ?? ""
        let phoneNumber = UserDefaults.standard.string(forKey: "userPhoneNumber") ?? ""
        let isTeamMember = UserDefaults.standard.bool(forKey: "isTeamMember")
        let teamModeRaw = UserDefaults.standard.string(forKey: "teamMode")
        
        if isAuthenticated && !phoneNumber.isEmpty {
            self.isAuthenticated = true
            self.isTeamMember = isTeamMember
            self.currentUser = User(name: name, phoneNumber: phoneNumber)
            if let teamModeRaw = teamModeRaw {
                self.teamMode = TeamMode(rawValue: teamModeRaw)
            }
        }
    }
    
    private func saveAuthenticationStatus() {
        UserDefaults.standard.set(true, forKey: "isAuthenticated")
        UserDefaults.standard.set(currentUser?.name, forKey: "userName")
        UserDefaults.standard.set(currentUser?.phoneNumber, forKey: "userPhoneNumber")
        UserDefaults.standard.set(isTeamMember, forKey: "isTeamMember")
    }
}

struct User {
    let name: String
    let phoneNumber: String
}