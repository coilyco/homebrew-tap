class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1152.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/aos-darwin-arm64"
    sha256 "48e29067bc383a32bff23c561d26b649d29954049123c7ce0f136361e4b80aab"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/aoscompose-darwin-arm64"
      sha256 "48e29067bc383a32bff23c561d26b649d29954049123c7ce0f136361e4b80aab"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/aosguard-darwin-arm64"
      sha256 "a921ff00629b48657aa6e49d0b0a969ec6875a13f1461a18de27089ca2c310f0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "80c4b3fbcf6f47afb46fb72daf46b34aaa34ea979a42dbfca64cbb78747b5450"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/aos-linux-amd64"
      sha256 "47798865f9db3d7e751f08be7765e3dfbb53fec8bd7954039588f72659ad5854"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/aoscompose-linux-amd64"
        sha256 "47798865f9db3d7e751f08be7765e3dfbb53fec8bd7954039588f72659ad5854"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/aosguard-linux-amd64"
        sha256 "b2ca7748b76ed01f48c4140c78b6c17a5659d2f96a0f57cd10cb588412cd12f8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/treehouse-linux-amd64"
        sha256 "3d034b9e99c69c7a1f3c157f87a9c634af366d0ce38663b0d9364ee9e100e461"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/aos-linux-arm64"
      sha256 "ee7d1de132146e61066eb57ef807614b4706c835d5298a251dbe46de0b30ab45"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/aoscompose-linux-arm64"
        sha256 "ee7d1de132146e61066eb57ef807614b4706c835d5298a251dbe46de0b30ab45"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/aosguard-linux-arm64"
        sha256 "e37d68bba2d31a1b3c4e23e746f0ca2145770366dbd97e74c23b1582f495e6ba"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1152.0/treehouse-linux-arm64"
        sha256 "41b8c2e1c6cf1b8c34ae195783bfb0f913379083648dddf6dbaaad35cbc23521"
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
