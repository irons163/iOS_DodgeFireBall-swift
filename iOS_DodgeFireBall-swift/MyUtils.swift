import AVFoundation
import Foundation

enum MyUtils {
    private static var backgroundMusicPlayer: AVAudioPlayer?

    static func preparePlayBackgroundMusic(_ filename: String) {
        guard let url = Bundle.main.url(forResource: filename, withExtension: nil) else {
            return
        }

        do {
            backgroundMusicPlayer = try AVAudioPlayer(contentsOf: url)
            backgroundMusicPlayer?.numberOfLoops = -1
            backgroundMusicPlayer?.prepareToPlay()
        } catch {
            backgroundMusicPlayer = nil
        }
    }

    static func playBackgroundMusic(_ filename: String) {
        preparePlayBackgroundMusic(filename)
        backgroundMusicPlayer?.play()
    }

    static func backgroundMusicPlayerStop() {
        backgroundMusicPlayer?.stop()
    }

    static func isBackgroundMusicPlayerPlaying() -> Bool {
        backgroundMusicPlayer?.isPlaying ?? false
    }

    static func backgroundMusicPlayerPause() {
        backgroundMusicPlayer?.pause()
    }

    static func backgroundMusicPlayerPlay() {
        backgroundMusicPlayer?.play()
    }
}
