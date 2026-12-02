class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.754.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/aos-darwin-arm64"
    sha256 "1e40231b595e4d1e0c69c116bfa5141774c03886ffea8fe61b92cc905cc6a11b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/aoscompose-darwin-arm64"
      sha256 "1e40231b595e4d1e0c69c116bfa5141774c03886ffea8fe61b92cc905cc6a11b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/aosguard-darwin-arm64"
      sha256 "d1c05c59b4f1273813c1c026f839be60b8474df611d9998ecc089d0c981d78dc"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "52093ed26f0a69c3f52896d12ea2b327ed2f3edfa02d68877ecf468606d89cac"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/aos-linux-amd64"
      sha256 "8acdb0f834db5bf98384be0d625dd69d6c13c51409f737a2d950ee5ef49a8ed2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/aoscompose-linux-amd64"
        sha256 "8acdb0f834db5bf98384be0d625dd69d6c13c51409f737a2d950ee5ef49a8ed2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/aosguard-linux-amd64"
        sha256 "13da03aea0fa294ff4dc3d8c28780c7c6cc16aa9868375efca73c0ecd0cf884f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/treehouse-linux-amd64"
        sha256 "d2fa7117e722a835d92f118c56bc20ac22b7658755300d8ce78a591e9d403c9c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/aos-linux-arm64"
      sha256 "e9396e94b6c041e1f09ef6993e78e999c7df96b7cb5200c53cd6fe03ac5334d9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/aoscompose-linux-arm64"
        sha256 "e9396e94b6c041e1f09ef6993e78e999c7df96b7cb5200c53cd6fe03ac5334d9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/aosguard-linux-arm64"
        sha256 "98ba92ed96815ab4e2bb71752afbd8aa6e027fb2e84f3abd2ad9ab329f1d2823"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.754.0/treehouse-linux-arm64"
        sha256 "d3eb551e7312a8a5a7ab088308265fe9f1159f64a83ee9008a5aa96fc759c627"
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
