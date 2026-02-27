// swift-tools-version: 6.2

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "TalkMirror",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .iOSApplication(
            name: "TalkMirror",
            targets: ["AppModule"],
            bundleIdentifier: "com.talkmirror.app",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .heart),
            accentColor: .presetColor(.indigo),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait
            ],
            capabilities: [
                .microphone(purposeString: "TalkMirror needs mic access to record your speech for analysis."),
                .speechRecognition(purposeString: "TalkMirror uses on-device speech recognition to transcribe your speech offline.")
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "."
        )
    ]
)
