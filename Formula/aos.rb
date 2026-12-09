class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.811.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/aos-darwin-arm64"
    sha256 "28946d5e1cc1799db326e895ea10c209d4fa09519898b95501d101ac1151a7b7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/aoscompose-darwin-arm64"
      sha256 "28946d5e1cc1799db326e895ea10c209d4fa09519898b95501d101ac1151a7b7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/aosguard-darwin-arm64"
      sha256 "b3f26c2e9a5f075ea7e927e134e6c95175ab02228b4775c1ca6a87bc214fcc59"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "cb827c0696ca5f681a616e84716b3a258f14bfc497f41b6216ae9bf153408764"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/aos-linux-amd64"
      sha256 "58bb4f21bd48cd36ee2b0455f88b5fd8e2991ff6a062b222015d8b432c61b778"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/aoscompose-linux-amd64"
        sha256 "58bb4f21bd48cd36ee2b0455f88b5fd8e2991ff6a062b222015d8b432c61b778"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/aosguard-linux-amd64"
        sha256 "456aa88c1d19d91b88c05e65a210630f13abdce97df9a69113ea5aff526a084e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/treehouse-linux-amd64"
        sha256 "16c9867ac220e87934a91d110e58aafbc7c802f98d268b3404702d5d24848f8a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/aos-linux-arm64"
      sha256 "e920df3098f8bcf3ab52ed06ea1fb01b666bb90229bc6ee9c170380465849f3e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/aoscompose-linux-arm64"
        sha256 "e920df3098f8bcf3ab52ed06ea1fb01b666bb90229bc6ee9c170380465849f3e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/aosguard-linux-arm64"
        sha256 "60ac00cc3a53116e00591017bdcd7ae6f9d0ffcbf3b9f7c18e5f64ba7afa51f4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.811.0/treehouse-linux-arm64"
        sha256 "5449db5b7d6545b1b9bc61f254202cbf4e6f37c2fad8c4b69e31bf1bbd3397eb"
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
