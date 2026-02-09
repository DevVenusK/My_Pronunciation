import ProjectDescription

// MARK: - Constants

let projectName = "MyPronunciation"
let organizationName = "DevVenusK"
let bundleIdPrefix = "com.devvenusk.mypronunciation"
let deploymentTargetVersion: DeploymentTargets = .iOS("17.0")

// MARK: - Project

let project = Project(
    name: projectName,
    organizationName: organizationName,
    targets: [
        // MARK: - App Target
        .target(
            name: "MyPronunciation",
            destinations: .iOS,
            product: .app,
            bundleId: bundleIdPrefix,
            deploymentTargets: deploymentTargetVersion,
            infoPlist: .extendingDefault(with: [
                "CFBundleDisplayName": "My Pronunciation",
                "NSMicrophoneUsageDescription": "발음 연습을 위해 마이크 접근이 필요합니다.",
                "NSSpeechRecognitionUsageDescription": "발음 평가를 위해 음성 인식 권한이 필요합니다.",
                "UILaunchStoryboardName": "LaunchScreen",
            ]),
            sources: ["Targets/MyPronunciation/Sources/**"],
            resources: ["Targets/MyPronunciation/Resources/**"],
            dependencies: [
                .target(name: "PronunciationCore"),
                .target(name: "PronunciationEvaluator"),
                .target(name: "WordRepository"),
                .target(name: "SpeechEngine"),
                .target(name: "PronunciationUI"),
            ]
        ),

        // MARK: - PronunciationCore (Domain Models)
        .target(
            name: "PronunciationCore",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleIdPrefix).core",
            deploymentTargets: deploymentTargetVersion,
            sources: ["Targets/PronunciationCore/Sources/**"],
            dependencies: []
        ),
        .target(
            name: "PronunciationCoreTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleIdPrefix).core.tests",
            deploymentTargets: deploymentTargetVersion,
            sources: ["Targets/PronunciationCore/Tests/**"],
            dependencies: [
                .target(name: "PronunciationCore"),
            ]
        ),

        // MARK: - PronunciationEvaluator (Pure Functions)
        .target(
            name: "PronunciationEvaluator",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleIdPrefix).evaluator",
            deploymentTargets: deploymentTargetVersion,
            sources: ["Targets/PronunciationEvaluator/Sources/**"],
            dependencies: [
                .target(name: "PronunciationCore"),
            ]
        ),
        .target(
            name: "PronunciationEvaluatorTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleIdPrefix).evaluator.tests",
            deploymentTargets: deploymentTargetVersion,
            sources: ["Targets/PronunciationEvaluator/Tests/**"],
            dependencies: [
                .target(name: "PronunciationEvaluator"),
            ]
        ),

        // MARK: - WordRepository (Word Data & Queries)
        .target(
            name: "WordRepository",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleIdPrefix).wordrepo",
            deploymentTargets: deploymentTargetVersion,
            sources: ["Targets/WordRepository/Sources/**"],
            dependencies: [
                .target(name: "PronunciationCore"),
            ]
        ),
        .target(
            name: "WordRepositoryTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleIdPrefix).wordrepo.tests",
            deploymentTargets: deploymentTargetVersion,
            sources: ["Targets/WordRepository/Tests/**"],
            dependencies: [
                .target(name: "WordRepository"),
            ]
        ),

        // MARK: - SpeechEngine (Speech Recognition & TTS)
        .target(
            name: "SpeechEngine",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleIdPrefix).speechengine",
            deploymentTargets: deploymentTargetVersion,
            sources: ["Targets/SpeechEngine/Sources/**"],
            dependencies: [
                .target(name: "PronunciationCore"),
            ]
        ),
        .target(
            name: "SpeechEngineTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleIdPrefix).speechengine.tests",
            deploymentTargets: deploymentTargetVersion,
            sources: ["Targets/SpeechEngine/Tests/**"],
            dependencies: [
                .target(name: "SpeechEngine"),
            ]
        ),

        // MARK: - PronunciationUI (SwiftUI Views)
        .target(
            name: "PronunciationUI",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleIdPrefix).ui",
            deploymentTargets: deploymentTargetVersion,
            sources: ["Targets/PronunciationUI/Sources/**"],
            dependencies: [
                .target(name: "PronunciationCore"),
                .target(name: "PronunciationEvaluator"),
                .target(name: "WordRepository"),
                .target(name: "SpeechEngine"),
            ]
        ),
        .target(
            name: "PronunciationUITests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleIdPrefix).ui.tests",
            deploymentTargets: deploymentTargetVersion,
            sources: ["Targets/PronunciationUI/Tests/**"],
            dependencies: [
                .target(name: "PronunciationUI"),
            ]
        ),

        // MARK: - UI Tests
        .target(
            name: "MyPronunciationUITests",
            destinations: .iOS,
            product: .uiTests,
            bundleId: "\(bundleIdPrefix).uitests",
            deploymentTargets: deploymentTargetVersion,
            sources: ["Targets/MyPronunciationUITests/Sources/**"],
            dependencies: [
                .target(name: "MyPronunciation"),
            ]
        ),
    ]
)
