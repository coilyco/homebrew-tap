class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1134.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/aos-darwin-arm64"
    sha256 "a75090477727bd8ae0b6ecafaefcb13e05639340d6464d82f9dba0b6a1a96250"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/aoscompose-darwin-arm64"
      sha256 "a75090477727bd8ae0b6ecafaefcb13e05639340d6464d82f9dba0b6a1a96250"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/aosguard-darwin-arm64"
      sha256 "1faac8d21c49ab71929ef0cfe0574e9b51fbba9f29570371410f0d1708236862"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "596fabcb858df114c00282bd3b37a41bc9993e7a485b655857265305fd5b2405"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/aos-linux-amd64"
      sha256 "9ae9edb4d564226e98df14125e22aeebfb065abe78ea68204f71002965b22550"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/aoscompose-linux-amd64"
        sha256 "9ae9edb4d564226e98df14125e22aeebfb065abe78ea68204f71002965b22550"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/aosguard-linux-amd64"
        sha256 "18977807789e95bd5a661744b8cfbe4d2d8272b511ca0e49e02da511a465039c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/treehouse-linux-amd64"
        sha256 "4c1cd6c160270f98b6417b3a69776f6f17b78c04d9b88c395b8e23678f98af04"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/aos-linux-arm64"
      sha256 "e64665989ade393e9d1e4b9b9f325ebef72ca2ddc688143ec2651e2b8c126a87"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/aoscompose-linux-arm64"
        sha256 "e64665989ade393e9d1e4b9b9f325ebef72ca2ddc688143ec2651e2b8c126a87"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/aosguard-linux-arm64"
        sha256 "ea1f0b4cf9c3bae80be201fdbf40cf229371a0ee91b624135ce69830baf100f3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1134.0/treehouse-linux-arm64"
        sha256 "9493ab9453f66248e803c12c4828165c7e6655e27ff15259b9a43c822faadb21"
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
