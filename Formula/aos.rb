class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.654.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aos-darwin-arm64"
    sha256 "fcee1b267e2282103873ef9b5de28b1becdbffc259b7f7d6f413e4dbdf8cee12"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aoscompose-darwin-arm64"
      sha256 "fcee1b267e2282103873ef9b5de28b1becdbffc259b7f7d6f413e4dbdf8cee12"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aosguard-darwin-arm64"
      sha256 "7f29f7655b2ce17ec739375453fdc6060336f0c835ad6bb39185de85818a87cc"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ba7548d8e2cd44e1ae64c045965a989ecdd561a54cf894f9fa62cd607175d501"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aos-linux-amd64"
      sha256 "556bc39398186e076403f276991ad7ae13f0a3b99a4bb3712df49b4abae1db0b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aoscompose-linux-amd64"
        sha256 "556bc39398186e076403f276991ad7ae13f0a3b99a4bb3712df49b4abae1db0b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aosguard-linux-amd64"
        sha256 "6e257552e284c88f3a9371b094d68fd6f584ed245dd676ac95b387716fb98152"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aterm-linux-amd64"
        sha256 "ada00720790758c326e6fb74737819ad301f4bf490cd740eba05c0b25d3ddff1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aos-linux-arm64"
      sha256 "be0e986829d5dbf00e884ba62a7ae466092bc63f0c3018696257fa2c1530951c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aoscompose-linux-arm64"
        sha256 "be0e986829d5dbf00e884ba62a7ae466092bc63f0c3018696257fa2c1530951c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aosguard-linux-arm64"
        sha256 "3069b1d73b39e3e325a2b0dbd8aaaf4b49ad94c81e60d544ca6524e64bdae8df"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.654.0/aterm-linux-arm64"
        sha256 "48e55620d51bb6e6990c7396e8fd9231e10444b0981e8dfec04cb72d97f2bdfd"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
