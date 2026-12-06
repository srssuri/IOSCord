import SwiftUI

struct RootView: View {
    @EnvironmentObject private var session: AppSession
    @State private var selectedGuild = PreviewData.guilds[0]
    @State private var selectedChannel = PreviewData.channels[0]
    @State private var draft = ""

    var body: some View {
        NavigationStack {
            HStack(spacing: 0) {
                guildRail
                channelPanel
                chatPanel
            }
            .background(Color(hex: 0x313338))
            .toolbar(.hidden, for: .navigationBar)
        }
        .onOpenURL { session.handleCallback($0) }
        .alert("IOSCord", isPresented: Binding(
            get: { session.statusMessage != nil },
            set: { if !$0 { session.statusMessage = nil } }
        )) {
            Button("OK", role: .cancel) { session.statusMessage = nil }
        } message: {
            Text(session.statusMessage ?? "")
        }
    }

    private var guildRail: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(Color(hex: 0x5865F2), in: RoundedRectangle(cornerRadius: 16))
                Rectangle().fill(Color.white.opacity(0.12)).frame(width: 30, height: 2)
                ForEach(PreviewData.guilds) { guild in
                    Button { selectedGuild = guild } label: {
                        Text(guild.shortName)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(Color(hexString: guild.tintHex), in: RoundedRectangle(cornerRadius: selectedGuild == guild ? 15 : 24))
                            .overlay(alignment: .leading) {
                                if selectedGuild == guild {
                                    Capsule().fill(.white).frame(width: 4, height: 30).offset(x: -10)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
                Button { session.signIn() } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Color(hex: 0x23A559))
                        .frame(width: 48, height: 48)
                        .background(Color(hex: 0x2B2D31), in: RoundedRectangle(cornerRadius: 24))
                }
            }
            .padding(.top, 12)
        }
        .frame(width: 68)
        .background(Color(hex: 0x1E1F22))
    }

    private var channelPanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(selectedGuild.name).font(.system(size: 16, weight: .bold)).foregroundStyle(.white)
                Text("Community").font(.caption).foregroundStyle(.white.opacity(0.45))
            }
            .padding(14)
            Divider().overlay(Color.white.opacity(0.08))
            HStack {
                Image(systemName: "chevron.down").font(.system(size: 10, weight: .bold))
                Text("TEXT CHANNELS").font(.system(size: 10, weight: .bold))
            }
            .foregroundStyle(.white.opacity(0.45))
            .padding(.horizontal, 12)
            .padding(.top, 18)
            ForEach(PreviewData.channels) { channel in
                Button { selectedChannel = channel } label: {
                    HStack(spacing: 7) {
                        Text("#").font(.system(size: 19, weight: .medium))
                        Text(channel.name).font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundStyle(selectedChannel == channel ? .white : Color.white.opacity(0.52))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(selectedChannel == channel ? Color.white.opacity(0.10) : .clear, in: RoundedRectangle(cornerRadius: 5))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 6)
            }
            Spacer()
            HStack(spacing: 8) {
                Circle().fill(Color(hex: 0x23A559)).frame(width: 30, height: 30)
                    .overlay(Text("G").font(.system(size: 12, weight: .bold)).foregroundStyle(.white))
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.displayName).font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                    Text("Preview mode").font(.system(size: 10)).foregroundStyle(.white.opacity(0.45))
                }
                Spacer(minLength: 0)
                Button { session.signIn() } label: {
                    Image(systemName: "gearshape.fill").foregroundStyle(.white.opacity(0.55))
                }
            }
            .padding(10)
            .background(Color(hex: 0x292B2F))
        }
        .frame(width: 174)
        .background(Color(hex: 0x2B2D31))
    }

    private var chatPanel: some View {
        VStack(spacing: 0) {
            HStack(spacing: 7) {
                Text("#").font(.system(size: 20, weight: .medium)).foregroundStyle(.white.opacity(0.45))
                Text(selectedChannel.name).font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                Spacer(minLength: 0)
                Image(systemName: "person.2.fill").foregroundStyle(.white.opacity(0.6))
            }
            .padding(.horizontal, 12)
            .frame(height: 52)
            .background(Color(hex: 0x313338))
            .overlay(alignment: .bottom) { Rectangle().fill(.black.opacity(0.2)).frame(height: 1) }

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("#").font(.system(size: 28, weight: .bold)).foregroundStyle(.white)
                            .frame(width: 54, height: 54)
                            .background(Color.white.opacity(0.08), in: Circle())
                        Text("Welcome to #\(selectedChannel.name)").font(.system(size: 19, weight: .bold)).foregroundStyle(.white)
                        Text(selectedChannel.topic).font(.system(size: 12)).foregroundStyle(.white.opacity(0.55))
                    }
                    .padding(.top, 24)
                    ForEach(PreviewData.messages) { message in
                        messageRow(message)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 18)
            }

            HStack(spacing: 9) {
                Image(systemName: "plus.circle.fill").font(.system(size: 22)).foregroundStyle(.white.opacity(0.55))
                TextField("Message #\(selectedChannel.name)", text: $draft, axis: .vertical)
                    .font(.system(size: 13))
                    .foregroundStyle(.white)
                    .lineLimit(1...4)
                Image(systemName: "face.smiling").foregroundStyle(.white.opacity(0.55))
            }
            .padding(11)
            .background(Color(hex: 0x383A40), in: RoundedRectangle(cornerRadius: 9))
            .padding(10)
            .background(Color(hex: 0x313338))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: 0x313338))
    }

    private func messageRow(_ message: ChatMessage) -> some View {
        HStack(alignment: .top, spacing: 9) {
            Circle().fill(message.isBot ? Color(hex: 0x5865F2) : Color(hex: 0x8B6CCF))
                .frame(width: 32, height: 32)
                .overlay(Text(message.initials).font(.system(size: 12, weight: .bold)).foregroundStyle(.white))
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(message.author).font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                    if message.isBot {
                        Text("BOT").font(.system(size: 8, weight: .heavy)).foregroundStyle(.white).padding(.horizontal, 4).padding(.vertical, 2).background(Color(hex: 0x5865F2), in: RoundedRectangle(cornerRadius: 3))
                    }
                    Text(message.timestamp).font(.system(size: 9)).foregroundStyle(.white.opacity(0.35))
                }
                Text(message.content).font(.system(size: 12)).foregroundStyle(Color(hex: 0xDBDEE1)).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

private extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255, opacity: 1)
    }

    init(hexString: String) {
        self.init(hex: UInt32(hexString, radix: 16) ?? 0x5865F2)
    }
}
