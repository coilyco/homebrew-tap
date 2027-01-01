class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1196.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/aos-darwin-arm64"
    sha256 "f2708d45279076938e35c8cc40d6cdce359891872d63d04ba54f4007f30a63a5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/aoscompose-darwin-arm64"
      sha256 "f2708d45279076938e35c8cc40d6cdce359891872d63d04ba54f4007f30a63a5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/aosguard-darwin-arm64"
      sha256 "b5314d7259a4b54695c90bc7e0c30eae3a332faaa66653ea6a125e0e1a28d130"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "33b2bc6a319e828f1bed5acc809bb19a36ac24fb230d9ad216afca0db25b7881"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/aos-linux-amd64"
      sha256 "4d5384755df8349c5d54a0b390d9a3612068be3bc8fba16cc8742fe3debf2014"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/aoscompose-linux-amd64"
        sha256 "4d5384755df8349c5d54a0b390d9a3612068be3bc8fba16cc8742fe3debf2014"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/aosguard-linux-amd64"
        sha256 "4a4bea843c39c5997fbc24bbd8c814ff73dc6e884a3419c8c4f8c85b7152f5e4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/treehouse-linux-amd64"
        sha256 "7ca156853dd9d553d7a3b68ab85e8706b245e5441af18db7ecac975985d88dcc"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/aos-linux-arm64"
      sha256 "67e6d3d2c6139c79a7d2402c0f81ff07c860cccae06b6d468299c7b814fecbe0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/aoscompose-linux-arm64"
        sha256 "67e6d3d2c6139c79a7d2402c0f81ff07c860cccae06b6d468299c7b814fecbe0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/aosguard-linux-arm64"
        sha256 "77ba53fa7cae853658f300092ca2f0b4cc3e368d4acda7504dbb8035adccca46"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1196.0/treehouse-linux-arm64"
        sha256 "1f4e3d24da915ff03930ebfed86e6ce52c9cd8edaa0cfaac8c772f220c17fe0e"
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
