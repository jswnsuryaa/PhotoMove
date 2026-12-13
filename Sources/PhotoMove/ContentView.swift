import SwiftUI

enum AppTheme {
    static let ink = Color(red: 0.055, green: 0.085, blue: 0.15)
    static let muted = Color(red: 0.40, green: 0.45, blue: 0.53)
    static let canvas = Color(red: 0.955, green: 0.972, blue: 0.996)
}

struct ContentView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        ZStack {
            background
            VStack(spacing: 20) {
                header
                HStack(alignment: .top, spacing: 18) {
                    connectionCard
                        .frame(width: 330)
                    destinationCard
                        .frame(maxWidth: .infinity)
                }
                .frame(height: 442)
                quickGuide
            }
            .padding(24)
        }
        .frame(minWidth: 880, minHeight: 680)
        .task {
            model.startIfNeeded()
        }
    }

    private var background: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.955, green: 0.972, blue: 0.996),
                    Color(red: 0.925, green: 0.949, blue: 0.984),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color(red: 0.18, green: 0.48, blue: 0.98).opacity(0.10))
                .frame(width: 420, height: 420)
                .blur(radius: 70)
                .offset(x: 390, y: -310)

            Circle()
                .fill(Color(red: 0.06, green: 0.71, blue: 0.58).opacity(0.08))
                .frame(width: 380, height: 380)
                .blur(radius: 80)
                .offset(x: -430, y: 320)
        }
        .ignoresSafeArea()
    }

    private var header: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 17, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.13, green: 0.49, blue: 0.98), Color(red: 0.03, green: 0.34, blue: 0.82)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.blue.opacity(0.24), radius: 12, y: 7)
                Image(systemName: "photo.stack.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 54, height: 54)

            VStack(alignment: .leading, spacing: 3) {
                Text("PhotoMove")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(red: 0.045, green: 0.08, blue: 0.15))
                Text("Pindahkan foto dari HP ke Mac tanpa kabel.")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(AppTheme.muted)
            }

            Spacer()

            statusBadge
        }
    }

    private var statusBadge: some View {
        HStack(spacing: 9) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
                .overlay(Circle().stroke(statusColor.opacity(0.18), lineWidth: 5))

            Text(model.serverState.label)
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundStyle(statusColor)

            if model.serverState == .failed {
                Button("Coba lagi") {
                    model.retryServer()
                }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.blue)
            }
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 9)
        .background(statusColor.opacity(0.08), in: Capsule())
        .overlay(Capsule().stroke(statusColor.opacity(0.14), lineWidth: 1))
    }

    private var statusColor: Color {
        switch model.serverState {
        case .starting: return .orange
        case .running: return Color(red: 0.05, green: 0.58, blue: 0.39)
        case .failed: return Color(red: 0.82, green: 0.22, blue: 0.29)
        }
    }

    private var connectionCard: some View {
        VStack(spacing: 15) {
            HStack {
                Label("Scan dari HP", systemImage: "qrcode")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(red: 0.08, green: 0.12, blue: 0.20))

                Spacer()

                Button {
                    model.copyConnectionLink()
                } label: {
                    Label("Salin", systemImage: "doc.on.doc")
                        .font(.system(size: 11.5, weight: .semibold))
                }
                .buttonStyle(.plain)
                .foregroundStyle(model.hasConnection ? Color.blue : AppTheme.muted.opacity(0.7))
                .disabled(!model.hasConnection)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.white)
                    .shadow(color: Color(red: 0.08, green: 0.19, blue: 0.38).opacity(0.10), radius: 18, y: 8)

                if let qrImage = model.qrImage {
                    Image(nsImage: qrImage)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .padding(20)
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                } else if model.serverState == .failed {
                    VStack(spacing: 10) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 28, weight: .medium))
                            .foregroundStyle(.orange)
                        Text(model.errorMessage ?? "Server belum siap")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(AppTheme.muted)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                } else if model.serverState == .running {
                    VStack(spacing: 10) {
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 30, weight: .medium))
                            .foregroundStyle(.orange)
                        Text("Hubungkan Mac ke Wi-Fi\nuntuk membuat QR")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(AppTheme.muted)
                            .multilineTextAlignment(.center)
                    }
                } else {
                    ProgressView()
                        .controlSize(.large)
                }
            }
            .frame(height: 242)

            VStack(spacing: 7) {
                Text("Buka Kamera di HP, lalu scan QR ini.")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(AppTheme.muted)

                if let connectionURL = model.connectionURL {
                    HStack(spacing: 7) {
                        Image(systemName: "link")
                            .font(.system(size: 9.5, weight: .bold))
                        Text(connectionURL)
                            .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    .foregroundStyle(Color(red: 0.30, green: 0.38, blue: 0.52))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.035), in: Capsule())
                    .textSelection(.enabled)
                } else {
                    Text("Wi-Fi belum terdeteksi")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AppTheme.muted)
                }
            }

            HStack(spacing: 7) {
                Image(systemName: "wifi")
                Text("HP dan Mac harus di Wi-Fi yang sama")
            }
            .font(.system(size: 10.5, weight: .medium))
            .foregroundStyle(AppTheme.muted)
        }
        .padding(18)
        .frame(maxHeight: .infinity)
        .background(cardBackground)
        .overlay(cardBorder)
    }

    private var destinationCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Label("Simpan ke", systemImage: "folder")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(red: 0.08, green: 0.12, blue: 0.20))
                Spacer()
                Button("Ganti folder") {
                    model.chooseDestination()
                }
                .buttonStyle(.plain)
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundStyle(.blue)
            }

            HStack(spacing: 13) {
                ZStack {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(Color.blue.opacity(0.09))
                    Image(systemName: "folder.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(.blue)
                }
                .frame(width: 45, height: 45)

                VStack(alignment: .leading, spacing: 2) {
                    Text(model.destinationURL.lastPathComponent)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.ink)
                        .lineLimit(1)
                    Text(model.destinationURL.path)
                        .font(.system(size: 10.5, weight: .regular, design: .monospaced))
                        .foregroundStyle(AppTheme.muted)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer(minLength: 8)

                Button {
                    model.openDestination()
                } label: {
                    Image(systemName: "arrow.up.forward.app")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 34, height: 34)
                        .background(Color.black.opacity(0.04), in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .foregroundStyle(AppTheme.muted)
                .help("Buka folder di Finder")
            }
            .padding(.top, 17)
            .padding(.bottom, 18)

            Rectangle()
                .fill(Color.black.opacity(0.055))
                .frame(height: 1)

            HStack(spacing: 9) {
                MetricTile(
                    icon: "photo.fill",
                    value: "\(model.receivedCount)",
                    label: "Diterima",
                    color: .blue
                )
                MetricTile(
                    icon: "internaldrive.fill",
                    value: formattedBytes(model.receivedBytes),
                    label: "Tersimpan",
                    color: Color(red: 0.03, green: 0.56, blue: 0.42)
                )
                MetricTile(
                    icon: "arrow.triangle.2.circlepath",
                    value: "\(model.duplicateCount)",
                    label: "Duplikat",
                    color: .orange
                )
            }
            .padding(.vertical, 17)

            Rectangle()
                .fill(Color.black.opacity(0.055))
                .frame(height: 1)

            HStack {
                Text("Aktivitas")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppTheme.ink)
                Spacer()
                if !model.uploads.isEmpty {
                    Button("Bersihkan") {
                        model.clearHistory()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(AppTheme.muted)
                }
            }
            .padding(.top, 15)
            .padding(.bottom, 8)

            if model.uploads.isEmpty {
                VStack(spacing: 9) {
                    Image(systemName: "tray")
                        .font(.system(size: 25, weight: .light))
                        .foregroundStyle(AppTheme.muted.opacity(0.6))
                    Text("Foto yang masuk akan muncul di sini")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AppTheme.muted)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 1) {
                        ForEach(model.uploads.prefix(20)) { upload in
                            UploadRow(upload: upload)
                        }
                    }
                }
                .frame(maxHeight: .infinity)
            }
        }
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(cardBackground)
        .overlay(cardBorder)
    }

    private var quickGuide: some View {
        HStack(spacing: 0) {
            GuideStep(number: "1", icon: "wifi", title: "Satu Wi-Fi", detail: "HP & Mac di jaringan yang sama")
            guideChevron
            GuideStep(number: "2", icon: "qrcode.viewfinder", title: "Scan QR", detail: "Buka Kamera lalu arahkan ke QR")
            guideChevron
            GuideStep(number: "3", icon: "photo.on.rectangle", title: "Pilih foto", detail: "Tekan kirim dan selesai")
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(.white.opacity(0.55), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.9), lineWidth: 1)
        )
    }

    private var guideChevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(AppTheme.muted.opacity(0.5))
            .padding(.horizontal, 14)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(Color.white.opacity(0.76))
            .shadow(color: Color(red: 0.08, green: 0.19, blue: 0.38).opacity(0.075), radius: 20, y: 10)
    }

    private var cardBorder: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .stroke(Color.white.opacity(0.95), lineWidth: 1)
    }
}

private struct MetricTile: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 9, weight: .semibold))
                Text(label)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(color.opacity(0.85))

            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.07, green: 0.11, blue: 0.18))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.055), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }
}

private struct UploadRow: View {
    let upload: UploadRecord

    var body: some View {
        HStack(spacing: 11) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.10))
                Image(systemName: upload.duplicate ? "arrow.triangle.2.circlepath" : "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(iconColor)
            }
            .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 2) {
                    Text(upload.fileName)
                    .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AppTheme.ink)
                    .lineLimit(1)
                    .truncationMode(.middle)

                HStack(spacing: 5) {
                    Text(formattedBytes(upload.byteCount))
                    Text("·")
                    Text(upload.uploadedAt, style: .relative)
                    if upload.duplicate {
                        Text("· sudah ada")
                    }
                }
                .font(.system(size: 10, weight: .regular))
                .foregroundStyle(AppTheme.muted)
            }

            Spacer(minLength: 4)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(Color.black.opacity(0.018), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
    }

    private var iconColor: Color {
        upload.duplicate ? .orange : Color(red: 0.03, green: 0.57, blue: 0.40)
    }
}

private struct GuideStep: View {
    let number: String
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.blue.opacity(0.08))
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.blue)
            }
            .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 1) {
                Text("\(number). \(title)")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(AppTheme.ink)
                Text(detail)
                    .font(.system(size: 9.5, weight: .regular))
                    .foregroundStyle(AppTheme.muted)
            }

            Spacer(minLength: 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private func formattedBytes(_ bytes: Int64) -> String {
    let formatter = ByteCountFormatter()
    formatter.countStyle = .file
    formatter.allowedUnits = [.useKB, .useMB, .useGB]
    formatter.isAdaptive = true
    return formatter.string(fromByteCount: bytes)
}
