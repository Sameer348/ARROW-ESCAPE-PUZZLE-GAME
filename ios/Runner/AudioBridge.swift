import AVFoundation
import Flutter

/// Offline audio for the game on iOS, on the same "arrowpuzzle/audio"
/// channel that Android implements in MainActivity.
///
/// Sounds are Flutter assets inside the app bundle (assets/sounds). Nothing
/// is streamed or downloaded. The audio session is "ambient": game sounds
/// mix with the user's own music and respect the silent switch.
final class AudioBridge: NSObject, FlutterPlugin {
  private static let effects = [
    "click": "sfx_click", "exit": "sfx_exit", "blocked": "sfx_blocked",
    "hint": "sfx_hint", "complete": "sfx_complete", "gameOver": "sfx_game_over",
    "star": "sfx_star", "undo": "sfx_undo",
  ]
  private static let voicesPerEffect = 3

  private let registrar: FlutterPluginRegistrar
  private var pools: [String: [AVAudioPlayer]] = [:]
  private var music: AVAudioPlayer?
  private var musicRequested = false

  init(registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
    super.init()
    try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
    try? AVAudioSession.sharedInstance().setActive(true)
    loadEffects()
    NotificationCenter.default.addObserver(
      self, selector: #selector(appDidBecomeActive),
      name: UIApplication.didBecomeActiveNotification, object: nil)
    NotificationCenter.default.addObserver(
      self, selector: #selector(appWillResignActive),
      name: UIApplication.willResignActiveNotification, object: nil)
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "arrowpuzzle/audio", binaryMessenger: registrar.messenger())
    let instance = AudioBridge(registrar: registrar)
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "play":
      if let name = call.arguments as? String { play(name) }
      result(nil)
    case "musicStart":
      musicRequested = true
      startMusic()
      result(nil)
    case "musicPause":
      musicRequested = false
      music?.pause()
      result(nil)
    case "release":
      music?.stop()
      music = nil
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func url(for file: String) -> URL? {
    let key = registrar.lookupKey(forAsset: "assets/sounds/\(file).caf")
    guard let path = Bundle.main.path(forResource: key, ofType: nil) else { return nil }
    return URL(fileURLWithPath: path)
  }

  private func loadEffects() {
    for (name, file) in Self.effects {
      guard let url = url(for: file) else { continue }
      var players: [AVAudioPlayer] = []
      for _ in 0..<Self.voicesPerEffect {
        if let p = try? AVAudioPlayer(contentsOf: url) {
          p.prepareToPlay()
          players.append(p)
        }
      }
      pools[name] = players
    }
  }

  private func play(_ name: String) {
    guard let players = pools[name], !players.isEmpty else { return }
    // Use an idle voice so rapid taps can overlap.
    let player = players.first(where: { !$0.isPlaying }) ?? players[0]
    player.currentTime = 0
    player.play()
  }

  private func startMusic() {
    if music == nil, let url = url(for: "music_loop") {
      music = try? AVAudioPlayer(contentsOf: url)
      music?.numberOfLoops = -1
      music?.volume = 0.35
      music?.prepareToPlay()
    }
    if let m = music, !m.isPlaying { m.play() }
  }

  @objc private func appWillResignActive() {
    music?.pause()
  }

  @objc private func appDidBecomeActive() {
    if musicRequested { startMusic() }
  }
}
