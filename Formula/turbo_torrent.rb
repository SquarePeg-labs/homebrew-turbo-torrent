class TurboTorrent < Formula
  desc "Turbo Torrent — Torrent search UI with qBittorrent integration (fake-media blocking)"
  homepage "https://github.com/SquarePeg-labs/turboT_win"
  url "https://github.com/SquarePeg-labs/homebrew-turbo-torrent/releases/download/v1.0.0/turbo-torrent-source.zip"
  sha256 "a328131fcc0cd60d4fbe0e91cb409b5dcddfaa782aad9c4f837b11524e031e92"
  version "1.0.0"
  license "MIT"

  head "https://github.com/SquarePeg-labs/turboT_win.git", branch: "main"

  depends_on "python@3.11"
  depends_on "pkg-config"

  # qtorrnt is not on public PyPI — must be installed from private index or local wheel
  resource "qtorrnt" do
    url "https://github.com/SquarePeg-labs/turboT_win.git",
        using: :git,
        branch: "main"
  end

  def install
    # Install Python dependencies
    system "python3", "-m", "pip", "install", "--upgrade", "pip"

    deps = %w[fastapi pydantic uvicorn[standard] httpx beautifulsoup4 lxml textual rich]
    system "python3", "-m", "pip", "install", *deps

    # qtorrnt — not available on public PyPI, warn user
    ohai "NOTE: qtorrnt is not on public PyPI."
    ohai "Install from your private index: pip install qtorrnt --index-url <your-index>"

    # Install application files
    prefix.install "app"
    prefix.install "tui.py"
    prefix.install "run_web.pyw"
    prefix.install "run_tui.cmd"
    prefix.install "run_web.ps1"
    prefix.install "run_tui.ps1"
    prefix.install "requirements.txt"
    prefix.install "cosine.toml"
    prefix.install "INSTALL.md"

    # Create wrapper scripts for macOS/Linux
    bin.install "run_web.sh" => "turbo-torrent-web"
    bin.install "run_tui.sh" => "turbo-torrent-tui"

    # Convenience wrapper that launches the web UI
    (bin/"turbo-torrent").write <<~EOS
      #!/bin/bash
      exec "#{prefix}/run_web.sh" "$@"
    EOS

    # Make all scripts executable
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

      Windows .msi installer:
        The one-click Windows MSI (TurboTorrent.msi) cannot be built on macOS/Linux.
        It requires the WiX Toolset on Windows:
          1. On Windows: winget install WiXToolset.Wix3
          2. pip install pyinstaller
          3. .\build_msi.ps1
        This produces TurboTorrent.msi in the dist/ folder.

      Configuration: ~/.config/turbo_torrent/
      ===========================================================================
    EOS
  end

  test do
    assert_match "Turbo Torrent", shell_output("#{bin}/turbo-torrent --help", 2)
  end
end
