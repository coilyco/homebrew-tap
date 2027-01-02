class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1200.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/aos-darwin-arm64"
    sha256 "b685906f340c22b7a8f82f982a4cc41402e15e4880db59b75a770b9214f6772d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/aoscompose-darwin-arm64"
      sha256 "b685906f340c22b7a8f82f982a4cc41402e15e4880db59b75a770b9214f6772d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/aosguard-darwin-arm64"
      sha256 "2b32950c2f6d95d9837df86ee17e8dc7f2b7f4223440bcd2e8d8c3abec3b518a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "63d79db9c080c9f39ae56f56cd842ce2aab76e1ac741a2666f6a48427bc9925d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/aos-linux-amd64"
      sha256 "fbb954a09bc0f3bb2605f31d94a792d3daa0e2d9db270c68ac6c21c66cd20e84"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/aoscompose-linux-amd64"
        sha256 "fbb954a09bc0f3bb2605f31d94a792d3daa0e2d9db270c68ac6c21c66cd20e84"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/aosguard-linux-amd64"
        sha256 "68d7dcea057f4523381a0b6c0e51071966884f32786c09d832f780b765880a47"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/treehouse-linux-amd64"
        sha256 "965b45841d60513c1ec80e2b2cb31081fa3b5e96c27ca1a5c17071c2934a015a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/aos-linux-arm64"
      sha256 "dce2936bb5e5e600d9d3147b2f567f63866c9ed784c0c29972d9e011697643e1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/aoscompose-linux-arm64"
        sha256 "dce2936bb5e5e600d9d3147b2f567f63866c9ed784c0c29972d9e011697643e1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/aosguard-linux-arm64"
        sha256 "11399fbe02d5b10f9284109903e674488ced53b245edf414cd85486511dc41af"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1200.0/treehouse-linux-arm64"
        sha256 "e8322791955c6c71ff37e355f16232bdb6b97fa2b268a3076e6c7c0c327ee9e0"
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
