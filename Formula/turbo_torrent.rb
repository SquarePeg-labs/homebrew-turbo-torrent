class TurboTorrent < Formula
  desc "Turbo Torrent — Torrent search UI with qBittorrent integration"
  homepage "https://github.com/SquarePeg-labs/turboT_win"
  url "https://github.com/SquarePeg-labs/turboT_win.git",
      using: :git,
      tag: "v1.0.0",
      revision: "v1.0.0"
  version "1.0.0"
  license "MIT"

  depends_on "python@3.11"
  depends_on "pkg-config"

  resource "qtorrnt" do
    url "https://github.com/SquarePeg-labs/turboT_win.git",
        using: :git,
        tag: "v1.0.0",
        revision: "v1.0.0"
  end

  def install
    # Install Python dependencies
    system "python3", "-m", "pip", "install", "--upgrade", "pip"

    deps = %w[fastapi pydantic uvicorn[standard] httpx beautifulsoup4 lxml textual rich]
    system "python3", "-m", "pip", "install", *deps

    # qtorrnt is not on public PyPI — install from source if available
    begin
      system "python3", "-m", "pip", "install", "qtorrnt"
    rescue
      odie "qtorrnt is not available on public PyPI. " \
           "Install it from your private index or local wheel before using Turbo Torrent."
    end

    # Install the application files
    prefix.install "app"
    prefix.install "tui.py"
    prefix.install "run_web.pyw"
    prefix.install "run_tui.cmd"
    prefix.install "run_web.ps1"
    prefix.install "run_tui.ps1"
    prefix.install "requirements.txt"
    prefix.install "cosine.toml"

    # Create wrapper scripts for the macOS/Linux launcher
    bin.install "run_web.sh" => "turbo-torrent-web"
    bin.install "run_tui.sh" => "turbo-torrent-tui"

    # Make scripts executable
    bin.each { |f| f.chmod 0755 }

    # Create a convenience wrapper that launches the web UI
    (bin/"turbo-torrent").write <<~EOS
      #!/bin/bash
      exec "#{prefix}/run_web.sh" "$@"
    EOS
    bin.chmod 0755, "turbo-torrent"
  end

  def caveats
    <<~EOS
      Turbo Torrent has been installed. To get started:

        turbo-torrent          # Start the web UI (opens browser)
        turbo-torrent-tui      # Start the terminal UI

      The web UI runs at http://127.0.0.1:7171

      NOTE: qBittorrent is required for downloading torrents.
      Install it separately and start its Web UI on port 8080:
        brew install qbittorrent   # macOS
        sudo apt install qbittorrent  # Linux

      Then configure qBittorrent Web UI:
        - Web UI port: 8080
        - Username: admin
        - Password: adminadmin

      qtorrnt is required for full functionality but is not
      available on public PyPI. Install it from your private
      index or local wheel:
        pip install qtorrnt --index-url <your-private-index>

      Configuration files are stored at:
        ~/.config/turbo_torrent/
    EOS
  end

  test do
    system "#{bin}/turbo-torrent", "--help"
  end
end
