class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.780.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/aos-darwin-arm64"
    sha256 "4f62517fe2cdb1062f85e4d72096fbd26e7b236b0796a5a96e2ed4f56b79c9cb"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/aoscompose-darwin-arm64"
      sha256 "4f62517fe2cdb1062f85e4d72096fbd26e7b236b0796a5a96e2ed4f56b79c9cb"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/aosguard-darwin-arm64"
      sha256 "7e1f2073b43c57047249d9d5fc59365ed785684f8a8a1794cd59ce9649261e83"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "35db58345c7ea2bea09812dfa1fb6182fe987011c9b48117c536c0c6c8942f73"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/aos-linux-amd64"
      sha256 "65deb6af2f0de07fc239c8c60de6e90e2d4abe078161699f46aa4e1c6f5c82ba"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/aoscompose-linux-amd64"
        sha256 "65deb6af2f0de07fc239c8c60de6e90e2d4abe078161699f46aa4e1c6f5c82ba"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/aosguard-linux-amd64"
        sha256 "f5d59e18b19f7fd74be444208b346059a6554724da17f1b1da2439e461fa1153"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/treehouse-linux-amd64"
        sha256 "938cb661caf61f1b23b16e5230e24b86d5c313a7e98f992a9d9c94b191c1c0c0"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/aos-linux-arm64"
      sha256 "0b6b41747fb8887da4bd3e020ed71a9b58e1f4b1601382483d2dace3abc25dbe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/aoscompose-linux-arm64"
        sha256 "0b6b41747fb8887da4bd3e020ed71a9b58e1f4b1601382483d2dace3abc25dbe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/aosguard-linux-arm64"
        sha256 "07781673f61c3dd4e0cf1e6c4fa637d9f201557543e9ebd35829584a39b9c057"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.780.0/treehouse-linux-arm64"
        sha256 "f88f37ce51e119e92b9ec625b9674242ffbff25f6059f1d9a374c42dba04abcc"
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
