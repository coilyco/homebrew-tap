class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1132.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/aos-darwin-arm64"
    sha256 "5fead6daa22d6d02f512047b63efab50a5833ca4b2fc20e8447b998ff0a41165"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/aoscompose-darwin-arm64"
      sha256 "5fead6daa22d6d02f512047b63efab50a5833ca4b2fc20e8447b998ff0a41165"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/aosguard-darwin-arm64"
      sha256 "7daed8121838dd2091cc7042a0531bcc78f7273ae42d640931b16071b84e6ecf"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5009e500f10a2ec8cdb403d0c0a022d826d836044744ccc789f2c74f847a5ffa"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/aos-linux-amd64"
      sha256 "f542f48697f723ef39d9320dc352902e89aad565b9061034d01716f6fd50c719"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/aoscompose-linux-amd64"
        sha256 "f542f48697f723ef39d9320dc352902e89aad565b9061034d01716f6fd50c719"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/aosguard-linux-amd64"
        sha256 "273e1515c8b39c55a3cc6ae4a4714cb05e6e4be4f65e1645044414decd03347c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/treehouse-linux-amd64"
        sha256 "343d39f9ddab2bbd9eaffcd183251849cfa4122748ad349542874e98b20fcfa6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/aos-linux-arm64"
      sha256 "59aefc008277baa3259a4fd3b71a51a39d1c92f0e4f398e9b9e17a71a9149b14"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/aoscompose-linux-arm64"
        sha256 "59aefc008277baa3259a4fd3b71a51a39d1c92f0e4f398e9b9e17a71a9149b14"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/aosguard-linux-arm64"
        sha256 "4d8b86d6238ec3d5dd38f674d92398f6d6d8173b5b894fc0c16f0c174f98a509"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1132.0/treehouse-linux-arm64"
        sha256 "8f87ed4ce2b0e5d1df03da8de3db3379775e2ab9fce3781ba38941dc70d68df9"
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
