class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1150.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/aos-darwin-arm64"
    sha256 "b572c852c0249d9dc5fa334b5fc8fc5896ca4afe3035b0c8645a9b97420f69eb"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/aoscompose-darwin-arm64"
      sha256 "b572c852c0249d9dc5fa334b5fc8fc5896ca4afe3035b0c8645a9b97420f69eb"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/aosguard-darwin-arm64"
      sha256 "9f52e6725e249feb955ef810f990fd4ce7dfc65273945fe2e0a1f44061f436eb"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0495221035d46715398201a26881b8bcf11d4fc663a89ab26fffb6335c852d53"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/aos-linux-amd64"
      sha256 "268377b43e649a732a1809bc4f5267e6124157b562138d5421bf28c881c3165d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/aoscompose-linux-amd64"
        sha256 "268377b43e649a732a1809bc4f5267e6124157b562138d5421bf28c881c3165d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/aosguard-linux-amd64"
        sha256 "4861331a89b5b48c4708617e16fc9aa0279b6f8159d9a0e99f6a21795993dbb2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/treehouse-linux-amd64"
        sha256 "0042c11c47560731486ba3bcab1e906f084ac0da0f43ac170dc97447eeaf6a0b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/aos-linux-arm64"
      sha256 "7d2b7721d4af42397036cb55642c9f99f3902637df44408ff4b6752f36a0bbfa"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/aoscompose-linux-arm64"
        sha256 "7d2b7721d4af42397036cb55642c9f99f3902637df44408ff4b6752f36a0bbfa"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/aosguard-linux-arm64"
        sha256 "b77d1e562dc5511f65a048e822575a9d8058c405235564f5961886f9a37a3856"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1150.0/treehouse-linux-arm64"
        sha256 "113a5baa874a3f56fd0203b754f86f795adec5ad3b20e5854c2508e0a1410855"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
