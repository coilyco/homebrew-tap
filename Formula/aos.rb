class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1017.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/aos-darwin-arm64"
    sha256 "bd2b04bb44d67f04cb0d49ccb4aae5fd12d04ba286f1194aec1aa98bd7a5dc6f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/aoscompose-darwin-arm64"
      sha256 "bd2b04bb44d67f04cb0d49ccb4aae5fd12d04ba286f1194aec1aa98bd7a5dc6f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/aosguard-darwin-arm64"
      sha256 "c84773ba15e975f55d032645d796f0b6aaed3176bccb75c1302a9f3c9ed2e125"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "345b241bff10f27c5e2088727e699b2e172946cf475e006ca10d3dcca238776e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/aos-linux-amd64"
      sha256 "8af43e982a74da5e2c5776d1320f096f01f0321030d947c8ccb5e645e1f6cbd2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/aoscompose-linux-amd64"
        sha256 "8af43e982a74da5e2c5776d1320f096f01f0321030d947c8ccb5e645e1f6cbd2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/aosguard-linux-amd64"
        sha256 "a245eec4ddc2a37b8d4cdcdc07f4a438cbc9005b68179fbbd817005d61488a3a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/treehouse-linux-amd64"
        sha256 "660193a2c39ffacfd362b58c586318dd646c14647e6e776814b516e720bf7a4d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/aos-linux-arm64"
      sha256 "050492dbef12d82b8a4e692edb10c7d441d2aab3abc3d57b4ebb68d65f1494b9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/aoscompose-linux-arm64"
        sha256 "050492dbef12d82b8a4e692edb10c7d441d2aab3abc3d57b4ebb68d65f1494b9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/aosguard-linux-arm64"
        sha256 "8d4e5780057b2cfbfc024d89bc5f9735a4e28208eb21b539e9927717f978492a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1017.0/treehouse-linux-arm64"
        sha256 "639b94897d536e448e801416d5950e280896afe856858d8410b512dfb22e0321"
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
