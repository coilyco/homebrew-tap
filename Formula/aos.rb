class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.763.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/aos-darwin-arm64"
    sha256 "a45a76db740146b29710fec4a03b3a287b0acd2bd2766ba2d917f1c1a9bccbec"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/aoscompose-darwin-arm64"
      sha256 "a45a76db740146b29710fec4a03b3a287b0acd2bd2766ba2d917f1c1a9bccbec"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/aosguard-darwin-arm64"
      sha256 "ebb630ccd8dcd89b747890dcfd70b0d45fc7997ac46132e9867dc80cfb6b3017"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3e02d1c5bcf38267b3212fa889fd0f604ce3b612ef7da269b33bf5eee16c366c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/aos-linux-amd64"
      sha256 "edc5b9e7d077c74a77995f83facb6f7921217a26f00d86022eb38ffdef9651a0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/aoscompose-linux-amd64"
        sha256 "edc5b9e7d077c74a77995f83facb6f7921217a26f00d86022eb38ffdef9651a0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/aosguard-linux-amd64"
        sha256 "93ba6fa61ae96b3e91e7b9657e340f01112627d43ce7e501506156fa39c230ea"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/treehouse-linux-amd64"
        sha256 "5f36ff4411890bd1cfaecd74bf7552ec1f8ac8ac25d45a6ce769c0aa8096375d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/aos-linux-arm64"
      sha256 "38d9ae22d587b52891b88121b4b99e14c96577368abf2a9a61f5d5abd252f9f3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/aoscompose-linux-arm64"
        sha256 "38d9ae22d587b52891b88121b4b99e14c96577368abf2a9a61f5d5abd252f9f3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/aosguard-linux-arm64"
        sha256 "009471236c84a7a40851420ae678643f70a682d0fbb9a57e8f0909d841f212b4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.763.0/treehouse-linux-arm64"
        sha256 "9a2ca21cfe1cd7aba9397773505cfe6ece495f8a302ec0e2e826f461cda0c549"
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
