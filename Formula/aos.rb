class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1110.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/aos-darwin-arm64"
    sha256 "a98c065b71a86894ff96d3984177e3dc70440aa3250381d3dac671b7337e623d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/aoscompose-darwin-arm64"
      sha256 "a98c065b71a86894ff96d3984177e3dc70440aa3250381d3dac671b7337e623d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/aosguard-darwin-arm64"
      sha256 "448907a82048742ea7083675e78f26568abcc132a15cb7025821e0c97ff15477"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8084bdf3c07f5e9f3010a58ef28c049843ac49ea31e4c41c64ce7f1b529a2090"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/aos-linux-amd64"
      sha256 "b1de2e8b0587183cf3829fa70f34b1f13cc0f14e98f1dfabc74ac1f915c87893"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/aoscompose-linux-amd64"
        sha256 "b1de2e8b0587183cf3829fa70f34b1f13cc0f14e98f1dfabc74ac1f915c87893"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/aosguard-linux-amd64"
        sha256 "f456d8162db7ffbe715716d02be1ee4fa91da9c9e1b6b93bc2a20dddb071779e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/treehouse-linux-amd64"
        sha256 "ffc9859bcd293687978e4d2485377e865086ee8a0def000c48bb398e29eeaa81"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/aos-linux-arm64"
      sha256 "ae4bffaa6b7ca8ae338dfccf3380f78d9d0fd92bbd272dcd1ea75f1d7142d924"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/aoscompose-linux-arm64"
        sha256 "ae4bffaa6b7ca8ae338dfccf3380f78d9d0fd92bbd272dcd1ea75f1d7142d924"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/aosguard-linux-arm64"
        sha256 "7469a9e8b76ae3902f0c04001cdb78af60b1a51b066095838faf264925ec0a2b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1110.0/treehouse-linux-arm64"
        sha256 "f032a9c3d78a555936eaee1bf3213f0430b3d3c122ef2c586a094eb71d1a66bc"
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
