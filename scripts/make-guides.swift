// 설치 안내 그림을 만든다. 사용법: swift scripts/make-guides.swift
//  - docs/first-open.png            README에 넣는 '처음 여는 방법' 그림
//  - Resources/dmg-background.tiff  dmg 창의 배경 그림
//  - Resources/settings-icon.png    dmg에 담는 '시스템 설정 열기' 바로가기의 아이콘
import AppKit
import SwiftUI

let blue = Color(red: 0.13, green: 0.39, blue: 0.90)
let ink = Color(red: 0.12, green: 0.13, blue: 0.16)
let sub = Color(red: 0.36, green: 0.38, blue: 0.43)

struct StepBadge: View {
    let number: Int
    var size: CGFloat = 30
    var body: some View {
        Text("\(number)").font(.system(size: size * 0.55, weight: .bold)).foregroundColor(.white)
            .frame(width: size, height: size).background(Circle().fill(blue))
    }
}

struct AppIcon: View {
    let size: CGFloat
    var body: some View {
        Image(nsImage: NSImage(contentsOfFile: "Resources/HangulToggle.icns")!).resizable().frame(width: size, height: size)
    }
}

/// 눌러야 하는 버튼은 빨간 테두리로 강조한다.
struct MockButton: View {
    let title: String
    var isTarget = false
    var width: CGFloat? = nil
    var body: some View {
        Text(title).font(.system(size: 14, weight: isTarget ? .bold : .regular)).foregroundColor(isTarget ? ink : sub)
            .padding(.horizontal, 14).padding(.vertical, 7).frame(width: width)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color(white: 0.90)))
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.red, lineWidth: 3).padding(-5).opacity(isTarget ? 1 : 0))
    }
}

struct Panel<Content: View>: View {
    let number: Int
    let title: String
    let detail: String
    @ViewBuilder let content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) { StepBadge(number: number); Text(title).font(.system(size: 19, weight: .bold)).foregroundColor(ink) }
            Text(detail).font(.system(size: 14.5)).foregroundColor(sub).lineSpacing(3).frame(height: 44, alignment: .topLeading)
            content.frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.white).shadow(color: .black.opacity(0.13), radius: 7, y: 2))
        }.frame(width: 340, height: 370)
    }
}

struct FirstOpenGuide: View {
    /// dmg 창에서는 2번 칸에 '시스템 설정 열기' 바로가기가 놓일 자리를 비워 둔다.
    var leavesRoomForShortcut = false

    private var blockedAppRow: some View {
        HStack(spacing: 14) {
            Text("Mac을 보호하기 위해\n‘HangulToggle.app’을(를)\n차단했습니다.").font(.system(size: 13)).foregroundColor(ink).lineSpacing(2).fixedSize()
            Spacer(minLength: 0)
            MockButton(title: "그래도 열기", isTarget: true).fixedSize()
        }.padding(12).padding(.trailing, 4).background(RoundedRectangle(cornerRadius: 10).fill(Color(white: 0.965)))
    }

    var body: some View {
        HStack(alignment: .top, spacing: 26) {
            Panel(number: 1, title: "경고 창에서 ‘완료’ 누르기", detail: "앱을 열면 이 창이 나옵니다.\n‘휴지통으로 이동’은 누르지 마세요.") {
                VStack(spacing: 14) {
                    AppIcon(size: 58)
                    Text("Apple은 ‘HangulToggle’에 … 악성 코드가\n없음을 확인할 수 없습니다.").font(.system(size: 14, weight: .semibold)).foregroundColor(ink).multilineTextAlignment(.center)
                    VStack(spacing: 12) {
                        MockButton(title: "완료", isTarget: true, width: 220)
                        MockButton(title: "휴지통으로 이동", width: 220)
                    }.padding(.top, 6)
                }
            }
            Panel(number: 2, title: "‘그래도 열기’ 누르기",
                  detail: leavesRoomForShortcut
                    ? "톱니바퀴를 두 번 눌러 설정을 열고\n‘보안’ 부분에서 버튼을 누르세요."
                    : "시스템 설정 → 개인정보 보호 및 보안을\n열고 ‘보안’ 부분까지 내리세요.") {
                VStack(alignment: .leading, spacing: 14) {
                    if leavesRoomForShortcut {
                        Spacer(minLength: 0)
                    } else {
                        Text("개인정보 보호 및 보안").font(.system(size: 16, weight: .bold)).foregroundColor(ink)
                        VStack(spacing: 9) { ForEach(0..<2, id: \.self) { _ in RoundedRectangle(cornerRadius: 5).fill(Color(white: 0.93)).frame(height: 20) } }
                        Text("보안").font(.system(size: 14, weight: .semibold)).foregroundColor(ink)
                    }
                    blockedAppRow
                }.padding(18)
            }
            Panel(number: 3, title: "한 번 더 확인하고 열기", detail: "다시 나온 창에서 ‘그래도 열기’를 누르고\nMac 암호를 입력하세요.") {
                VStack(spacing: 14) {
                    MockButton(title: "그래도 열기", isTarget: true, width: 200)
                    Image(systemName: "arrow.down").font(.system(size: 18, weight: .bold)).foregroundColor(sub)
                    HStack(spacing: 8) {
                        Image(systemName: "keyboard").font(.system(size: 19))
                        Text("한").font(.system(size: 17, weight: .medium))
                    }.foregroundColor(ink).padding(.horizontal, 18).padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 9).fill(Color(white: 0.92)))
                    Text("메뉴 막대에 이 아이콘이 보이면\n설치가 끝났습니다.\n다음부터는 바로 열립니다.").font(.system(size: 14.5)).foregroundColor(ink).multilineTextAlignment(.center).lineSpacing(3)
                }
            }
        }.padding(30).background(Color(red: 0.95, green: 0.96, blue: 0.98))
    }
}

struct DmgBackground: View {
    private let background = Color(red: 0.95, green: 0.96, blue: 0.98)
    private let guideScale: CGFloat = 0.8

    private func heading(_ text: String, x: CGFloat, y: CGFloat) -> some View {
        Text(text).font(.system(size: 17, weight: .bold)).foregroundColor(ink).fixedSize().position(x: x, y: y)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            background
            heading("앱을 Applications 폴더로 끌어다 놓으세요", x: 455, y: 32)
            Image(systemName: "arrow.right").font(.system(size: 40, weight: .bold)).foregroundColor(blue).position(x: 455, y: 122)
            Rectangle().fill(Color(white: 0.82)).frame(width: 860, height: 1).position(x: 455, y: 212)
            FirstOpenGuide(leavesRoomForShortcut: true).scaleEffect(guideScale, anchor: .topLeading).offset(x: 2, y: 244)
            heading("처음 열 때 막히면 그림대로 하세요 (한 번만)", x: 455, y: 236)
        }
        // 사용자의 Finder 설정에 따라 창이 더 크게 열려도 흰 여백이 보이지 않게 배경색을 넓힌다.
        .frame(width: 1400, height: 900, alignment: .topLeading)
    }
}

/// '시스템 설정 열기' 바로가기의 아이콘.
struct SettingsIcon: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 94)
            .fill(LinearGradient(colors: [Color(white: 0.62), Color(white: 0.40)], startPoint: .top, endPoint: .bottom))
            .overlay(Image(systemName: "gearshape.fill").font(.system(size: 270)).foregroundColor(.white))
            .frame(width: 420, height: 420).frame(width: 512, height: 512)
    }
}

@MainActor func bitmap<V: View>(_ view: V, scale: CGFloat) -> NSBitmapImageRep {
    let renderer = ImageRenderer(content: view.environment(\.colorScheme, .light))
    renderer.scale = scale
    let image = renderer.cgImage!
    let rep = NSBitmapImageRep(cgImage: image)
    rep.size = NSSize(width: CGFloat(image.width) / scale, height: CGFloat(image.height) / scale)
    return rep
}

MainActor.assumeIsolated {
    let guide = bitmap(FirstOpenGuide(), scale: 2).representation(using: .png, properties: [:])!
    try! guide.write(to: URL(fileURLWithPath: "docs/first-open.png"))
    try! bitmap(SettingsIcon(), scale: 1).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "Resources/settings-icon.png"))
    // 일반 화면용과 레티나용을 한 파일에 담는다.
    let reps = [bitmap(DmgBackground(), scale: 1), bitmap(DmgBackground(), scale: 2)]
    try! NSBitmapImageRep.representationOfImageReps(in: reps, using: .tiff, properties: [.compressionMethod: NSBitmapImageRep.TIFFCompression.lzw.rawValue])!
        .write(to: URL(fileURLWithPath: "Resources/dmg-background.tiff"))
}
