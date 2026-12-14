class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.888.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/aos-darwin-arm64"
    sha256 "50ab3ed2a62afa9e195424b5d218f182cfb8012b287eaa35297902c18ab46fa4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/aoscompose-darwin-arm64"
      sha256 "50ab3ed2a62afa9e195424b5d218f182cfb8012b287eaa35297902c18ab46fa4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/aosguard-darwin-arm64"
      sha256 "e8d64289605d14034f1dc0f016e8ef90e0d678b7f6abd64225bdae2331c025d1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c93c97c88aff6e5df629e8278c70dffc91dca2d6d3baad29bc0bca5c8897d413"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/aos-linux-amd64"
      sha256 "d511420388ce97f8fdf1d69576af2a8dced2c5b09373442bce67744c1562aad9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/aoscompose-linux-amd64"
        sha256 "d511420388ce97f8fdf1d69576af2a8dced2c5b09373442bce67744c1562aad9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/aosguard-linux-amd64"
        sha256 "1dc9fb70f98dacb010f476b5762c1262772c10f81053d2c8fd7cac304021ecb6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/treehouse-linux-amd64"
        sha256 "771c25445bd9d9990f3cc9f0384b9caf5aa55e76f7144ba00d0a76d3be21e750"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/aos-linux-arm64"
      sha256 "7fc15e0c784e2ee2463740d71e5b47f03555d0d42969cc8d2678d4c2a22e8f49"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/aoscompose-linux-arm64"
        sha256 "7fc15e0c784e2ee2463740d71e5b47f03555d0d42969cc8d2678d4c2a22e8f49"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/aosguard-linux-arm64"
        sha256 "12af0d3ea0aeeff2f88021b8152b4148fb2c63ee58ed8ce3cc921392fb464262"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.888.0/treehouse-linux-arm64"
        sha256 "785b753e245951f401906d23f30bbf6bcc5368f47c52b949f93238ba81fa59b2"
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
