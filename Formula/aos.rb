class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.727.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/aos-darwin-arm64"
    sha256 "914801161f2266cca1c92b3103da5ef48942ce6e71c86444d2f0c377618bdaa4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/aoscompose-darwin-arm64"
      sha256 "914801161f2266cca1c92b3103da5ef48942ce6e71c86444d2f0c377618bdaa4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/aosguard-darwin-arm64"
      sha256 "1bb2b468cd446e8a7591c4051481c7d579cc97ac2975714e325ddd6ba62e42fa"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d26c0e7847cd6b35d7b59ec9900f5e3bb7d69c359a51c3bdafd750c535bd38d0"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/aos-linux-amd64"
      sha256 "d0036f1faeae7d7eec1b26c230cf2a33995115054a16709dad96f2df76fab1c0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/aoscompose-linux-amd64"
        sha256 "d0036f1faeae7d7eec1b26c230cf2a33995115054a16709dad96f2df76fab1c0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/aosguard-linux-amd64"
        sha256 "7926c75b8c88f62f38c2bcc490b310529995440481a73ea1bc8db1a0674db06d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/treehouse-linux-amd64"
        sha256 "8a8f6ed2e3c7bb8cb7a29987bf0999e1f58980fedf4166910697723e085731c5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/aos-linux-arm64"
      sha256 "e7d350861efee9c6d98586956d429398ebc42d84349c24222bdcc290c9eaf2ac"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/aoscompose-linux-arm64"
        sha256 "e7d350861efee9c6d98586956d429398ebc42d84349c24222bdcc290c9eaf2ac"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/aosguard-linux-arm64"
        sha256 "9e76f4573975a26ff33183f81e3f77bc310c4595f23b770867ac50eee812d08d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.727.0/treehouse-linux-arm64"
        sha256 "96ace053b79fd9cd5924f5165a07ad8cc2eda88a7bc1c6a68c3df65aef2017bf"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
