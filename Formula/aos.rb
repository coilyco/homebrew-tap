class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.798.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/aos-darwin-arm64"
    sha256 "a6d310078dbf0fc79d29ea36654e829887002986f61fe7dbf73cb44afdcc2d9d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/aoscompose-darwin-arm64"
      sha256 "a6d310078dbf0fc79d29ea36654e829887002986f61fe7dbf73cb44afdcc2d9d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/aosguard-darwin-arm64"
      sha256 "0c5c50b1134a0f80ab36235fa847025876a230b92c60933843953f4a088a1ba3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9c652915dfd3f8b294b4275218e95365a8e08b2762f6dae1dc9c18dbbe7f792e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/aos-linux-amd64"
      sha256 "4497a15ab45382a60da686010dcc6071d16426ebd6acac942c64ef3b21a3024a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/aoscompose-linux-amd64"
        sha256 "4497a15ab45382a60da686010dcc6071d16426ebd6acac942c64ef3b21a3024a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/aosguard-linux-amd64"
        sha256 "a9d0448e047afbcfa2351fb9cc0e4128b62c829f32819b765d75cd4d639364cf"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/treehouse-linux-amd64"
        sha256 "48d8b1faaca7d5d781b1b38521c0ef5a93809134ee0d1dc9b4ffb9da1b47d879"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/aos-linux-arm64"
      sha256 "0e6de8c88c663f60604e2cd6d18f16587fa52a5f1cf88db4de8f671515d289bc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/aoscompose-linux-arm64"
        sha256 "0e6de8c88c663f60604e2cd6d18f16587fa52a5f1cf88db4de8f671515d289bc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/aosguard-linux-arm64"
        sha256 "8a22a4516e8365df6ccc7f97ba66ee5db2c56e32d655e63119890561880d2073"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.798.0/treehouse-linux-arm64"
        sha256 "d3cdd0d060c6906354f8b3126928821ff76e90f19618ec9ee3ad22ca21bca9bb"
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
