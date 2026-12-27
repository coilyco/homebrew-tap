class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1101.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1101.0/aos-darwin-arm64"
    sha256 "300345078272cd1fb1b0fa9e3576c2bd4240b5a0a2812d76c62488aed2062eff"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1101.0/aoscompose-darwin-arm64"
      sha256 "300345078272cd1fb1b0fa9e3576c2bd4240b5a0a2812d76c62488aed2062eff"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1101.0/aosguard-darwin-arm64"
      sha256 "22156c41dcf4151f9ecd59d1d3ddd097272099c7783277f14ce1d76892f88237"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1101.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4a95f8c06a8e24c9e65859ae7109031d8e478138cff3394174cefa9b2ba804f4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1101.0/aos-linux-amd64"
      sha256 "42c9ec7f4b92c20c09189737ed5f740b3b2d6bb156b3f6bd6db8815f6284b889"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1101.0/aoscompose-linux-amd64"
        sha256 "42c9ec7f4b92c20c09189737ed5f740b3b2d6bb156b3f6bd6db8815f6284b889"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1101.0/aosguard-linux-amd64"
        sha256 "2ff9956ee53065dd3fc5ce969244c5e3c26031d5d519af077e1db94d1ed94698"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1101.0/treehouse-linux-amd64"
        sha256 "5814a7407ec714f2816e5f1b83f0db57152a6c54ea8939f22cd9637376127a48"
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
