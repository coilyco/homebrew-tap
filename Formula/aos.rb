class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.934.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/aos-darwin-arm64"
    sha256 "4ae0b5aacae65704ed0149c4f0d357aed303c675744f96b77d43903299fb1e64"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/aoscompose-darwin-arm64"
      sha256 "4ae0b5aacae65704ed0149c4f0d357aed303c675744f96b77d43903299fb1e64"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/aosguard-darwin-arm64"
      sha256 "65548b3497cba8d5117b6097621901f6dec9a72f339c8683241585e1fc3c661f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "30012fbb5680690643a5ab08a10a1607e72959a35117e162cf60612ea196037a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/aos-linux-amd64"
      sha256 "b40ac54c0c57e68197930199f33f9b405b2574e607782bd73049723e996a4da2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/aoscompose-linux-amd64"
        sha256 "b40ac54c0c57e68197930199f33f9b405b2574e607782bd73049723e996a4da2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/aosguard-linux-amd64"
        sha256 "5e10337154ceecacf98c2f74c7cef97b2f8b8147af215a6a8a7e0fcdddfff1a4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/treehouse-linux-amd64"
        sha256 "826a712e3000765cd2fe824bcd341f12756c9a261b81ecab2de2af82b029d6fd"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/aos-linux-arm64"
      sha256 "da96b13794af3c062612a84536f12c42d6c5b4d95009ad470ec1682149129ee1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/aoscompose-linux-arm64"
        sha256 "da96b13794af3c062612a84536f12c42d6c5b4d95009ad470ec1682149129ee1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/aosguard-linux-arm64"
        sha256 "02c06fd78d3e23f72501c86f3f56ae57273bd943220ac55daf7a9e57d9b5332d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.934.0/treehouse-linux-arm64"
        sha256 "742873a16079855f043e203605a427ed0cf6e235d08b95987e354ed77eecdf60"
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
