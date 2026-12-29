class TurboTorrent < Formula
  desc "Turbo Torrent — Torrent search UI with qBittorrent integration (fake-media blocking)"
  homepage "https://github.com/SquarePeg-labs/turboT_win"
  version "1.2.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/SquarePeg-labs/turboT_win/releases/download/v1.2.0/turbo-torrent-darwin-arm64.tar.gz"
      sha256 ""
    else
      url "https://github.com/SquarePeg-labs/turboT_win/releases/download/v1.2.0/turbo-torrent-darwin-amd64.tar.gz"
      sha256 ""
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/SquarePeg-labs/turboT_win/releases/download/v1.2.0/turbo-torrent-linux-arm64.tar.gz"
      sha256 ""
    else
      url "https://github.com/SquarePeg-labs/turboT_win/releases/download/v1.2.0/turbo-torrent-linux-amd64.tar.gz"
      sha256 "3fa0241ce3ac59147373bcd48b270f351796ebca719b9caa80e46c143814bd2c"
    end
  end

  depends_on "python@3.11"
  depends_on "pkg-config"

  def install
    prefix.install "app"
    prefix.install "tui.py"
    prefix.install "run_web.pyw"
    prefix.install "run_tui.cmd"
    prefix.install "run_web.ps1"
    prefix.install "run_tui.ps1"
    prefix.install "requirements.txt"
    prefix.install "cosine.toml"
    prefix.install "INSTALL.md"

    bin.install "run_web.sh" => "turbo-torrent-web"
    bin.install "run_tui.sh" => "turbo-torrent-tui"

    (bin/"turbo-torrent").write <<~EOS
      #!/bin/bash
      exec "#{prefix}/run_web.sh" "$@"
    EOS

    bin.each { |f| f.chmod 0755 }
  end

  def caveats
    <<~EOS
      ===========================================================================
      Turbo Torrent v#{version} — Installed via Homebrew tap
      ===========================================================================

      Quick start:
        turbo-torrent          # Start web UI (opens browser at http://127.0.0.1:7171)
        turbo-torrent-tui      # Start terminal UI
        turbo-torrent-web      # Start web UI directly

      IMPORTANT — qBittorrent required for downloads:
        macOS:  brew install qbittorrent
        Linux:  sudo apt install qbittorrent
        Then start qBittorrent with Web UI on port 8080 (user: admin, pass: adminadmin)

      qtorrnt dependency:
        qtorrnt is NOT on public PyPI. Install from your private index:
          pip install qtorrnt --index-url <your-private-index>

      Configuration: ~/.config/turbo_torrent/
      ===========================================================================
    EOS
  end

  test do
    assert_match "Turbo Torrent", shell_output("#{bin}/turbo-torrent --help", 2)
  end
end