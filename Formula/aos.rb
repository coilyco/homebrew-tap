class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.937.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/aos-darwin-arm64"
    sha256 "eede80d35fc0d6641ebba8aabd175367f7c4b6598ba671258c6de67b24104c15"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/aoscompose-darwin-arm64"
      sha256 "eede80d35fc0d6641ebba8aabd175367f7c4b6598ba671258c6de67b24104c15"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/aosguard-darwin-arm64"
      sha256 "8797a2029ab2b3ba5e82fde08226d998aec3d2dcfc2a830f8d74e23127503d2e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b0e7e5c3b6bef6dabdc85f6825a30035f5b25096c61cdd60b3d8fd74aa6b2b4a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/aos-linux-amd64"
      sha256 "98206bf8158baa08679fbb160989236c43380e0f5f66188fd462558798bca7d8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/aoscompose-linux-amd64"
        sha256 "98206bf8158baa08679fbb160989236c43380e0f5f66188fd462558798bca7d8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/aosguard-linux-amd64"
        sha256 "3d4600785ef45b055e99b6b64fc97223a6cdd111648598e34ed623727837d382"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/treehouse-linux-amd64"
        sha256 "00eb0c2bda560f11bf79994ec2a0bbf3486a6d4914678ace68984414136478f4"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/aos-linux-arm64"
      sha256 "55e20da87a184b6ed573887517e16ad87e13bb07ec2402d16d94eb2f577eedea"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/aoscompose-linux-arm64"
        sha256 "55e20da87a184b6ed573887517e16ad87e13bb07ec2402d16d94eb2f577eedea"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/aosguard-linux-arm64"
        sha256 "b13954664ef43f0fb836003b9cb9bcb062c0d11a5747b4146d0f714ff5b59ce6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.937.0/treehouse-linux-arm64"
        sha256 "6253b27c02bb75b26290e4c93aa629812a0a0a92d13fbe8cbd58d03d0cafa1c1"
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
