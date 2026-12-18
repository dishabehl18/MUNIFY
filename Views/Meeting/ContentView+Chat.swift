//
//  ContentView+Chat.swift
//  MUNIFY
//
//  Committee chat: messages, chits (POIs) and document upload.
//

import SwiftUI
import UniformTypeIdentifiers

extension ContentView {

    // MARK: - CHAT SHEET (messages, chits, document upload)

    var chatSheet: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(messages) { message in
                            chatBubble(message)
                        }
                    }
                    .padding()
                }

                Divider()

                if selectedRole == .delegate {
                    Picker("Type", selection: $chatMode) {
                        ForEach(ChatMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.top, 8)
                }

                if chatMode == .message || selectedRole != .delegate {
                    HStack {
                        Text("To:")
                            .foregroundStyle(Theme.textSecondary)

                        Picker("Recipient", selection: $chatRecipient) {
                            Text("Everyone").tag("Everyone")

                            ForEach(approvedParticipants.filter {
                                $0.id != myID
                            }) { participant in
                                Text(participant.name)
                                    .tag(participant.name)
                            }
                        }
                        .pickerStyle(.menu)

                        Spacer()
                    }
                    .padding(.horizontal)
                } else {
                    Text("Chits (POIs) go to the Executive Board.")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.horizontal)
                        .padding(.top, 6)
                }

                HStack(spacing: 10) {
                    TextField(chatMode == .chit && selectedRole == .delegate
                              ? "Write your chit (POI)..." : "Write a message...",
                              text: $chatText)
                        .padding(11)
                        .munSurface(radius: 10)
                        .onSubmit {
                            sendMessage()
                        }

                    Button {
                        sendMessage()
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .foregroundStyle(.white)
                            .frame(width: 42, height: 42)
                            .background(Theme.blue)
                            .clipShape(Circle())
                    }
                }
                .padding()
            }
            .navigationTitle("Committee Chat")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showDocumentImporter = true
                    } label: {
                        Label("Upload document", systemImage: "paperclip")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        showChat = false
                    }
                }
            }
            .fileImporter(isPresented: $showDocumentImporter, allowedContentTypes: [.item]) { result in
                if case .success(let url) = result {
                    uploadedDocuments.append(url.lastPathComponent)
                    messages.append(
                        ChatMessage(sender: name,
                                    message: "📎 Uploaded \(url.lastPathComponent)",
                                    recipient: "Everyone"))
                    Haptics.success()
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    func chatBubble(_ message: ChatMessage) -> some View {
        let mine = message.sender == name

        return VStack(
            alignment: mine ? .trailing : .leading,
            spacing: 4
        ) {
            Text(mine ? "You" : message.sender)
                .font(.caption.bold())

            Text(message.message)
                .padding(11)
                .foregroundStyle(mine ? Color.white : Theme.text)
                .background(mine ? Theme.blue : Theme.tile)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            if message.recipient != "Everyone" {
                Text("Private to \(message.recipient)")
                    .font(.caption2)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(
            maxWidth: .infinity,
            alignment: mine ? .trailing : .leading
        )
    }
}
