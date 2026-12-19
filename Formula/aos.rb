class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.972.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/aos-darwin-arm64"
    sha256 "31641acc38cf7bfd7f447c1ce208072f36804ba83e18112c4a6f9d37abbe640c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/aoscompose-darwin-arm64"
      sha256 "31641acc38cf7bfd7f447c1ce208072f36804ba83e18112c4a6f9d37abbe640c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/aosguard-darwin-arm64"
      sha256 "97c662bd82d8b48c01eff433d449de4bd9f4c77df54f3f54ee575fd3af70dfd9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "760973d747f446ffea1bc618351e827933d98bd6ea77997c8ab8b68db89d8529"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/aos-linux-amd64"
      sha256 "f70342dda53cdd73c803d8df13e4659eb691ecc2a4dab8541c1facd451b10585"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/aoscompose-linux-amd64"
        sha256 "f70342dda53cdd73c803d8df13e4659eb691ecc2a4dab8541c1facd451b10585"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/aosguard-linux-amd64"
        sha256 "72de15de47b191cc793857697eab5f55a3b122c0a6161596b4358405bbfc1245"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/treehouse-linux-amd64"
        sha256 "63142174e9c3b1de0969d8985c7737bb398195139163e25933ee23a513986f41"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/aos-linux-arm64"
      sha256 "c2044d0b653c6cce1355c220af0dd8516cd6576e26b8b036a6fc92afc6b7f569"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/aoscompose-linux-arm64"
        sha256 "c2044d0b653c6cce1355c220af0dd8516cd6576e26b8b036a6fc92afc6b7f569"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/aosguard-linux-arm64"
        sha256 "9552f97c69475a5293711288a349084c1309404f0d8e0c8f445c4380d0dd4d6f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.972.0/treehouse-linux-arm64"
        sha256 "3664a39d8e15782b73577ce14a4e51c8325515cb19888801a83c0f44d47cd3aa"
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
