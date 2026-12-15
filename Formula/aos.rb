class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.948.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/aos-darwin-arm64"
    sha256 "cfffee298aef7e969de4d8480e66594551f6b43662a7437e917c19764cb3f845"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/aoscompose-darwin-arm64"
      sha256 "cfffee298aef7e969de4d8480e66594551f6b43662a7437e917c19764cb3f845"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/aosguard-darwin-arm64"
      sha256 "41141b08cb8c548d8e04c9b7bf3f3aef63cccf4190e599add24f2fd400e57ea6"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fd71d78feb5ee98ef90412e026873631e9d1a2b58d422563268b92769f01ab8f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/aos-linux-amd64"
      sha256 "163b400ef2187771b76d81134d73edd4733424668c86dfc81ac14fe34bc303ae"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/aoscompose-linux-amd64"
        sha256 "163b400ef2187771b76d81134d73edd4733424668c86dfc81ac14fe34bc303ae"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/aosguard-linux-amd64"
        sha256 "96e8aaa3bfeaf099db3d90e8cf18d059ba6d843a083e1bc47a2a6447681bca73"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/treehouse-linux-amd64"
        sha256 "cae125a521482022e89343d4a9a982eca8abbada6507d68fdca953b07d148f05"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/aos-linux-arm64"
      sha256 "5da09cce51d56f943b68995d8cfcadd8bf0356ddca9f67d109cb9a1838d2cc2a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/aoscompose-linux-arm64"
        sha256 "5da09cce51d56f943b68995d8cfcadd8bf0356ddca9f67d109cb9a1838d2cc2a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/aosguard-linux-arm64"
        sha256 "fb57fd85904fed40e7d34da41119706cfca62bce2cb61dda05e0073c37425260"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.948.0/treehouse-linux-arm64"
        sha256 "e3c65b1effbdbf2b55951f3049b5edfd6e81b37a86e0850b6e33611005c9e2fa"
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
