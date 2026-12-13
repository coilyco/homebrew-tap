class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.827.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/aos-darwin-arm64"
    sha256 "5fd76bd11f50d5a0e8093d2c0d6f8ff9a6601c8abddce8cb490871b12a1988c0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/aoscompose-darwin-arm64"
      sha256 "5fd76bd11f50d5a0e8093d2c0d6f8ff9a6601c8abddce8cb490871b12a1988c0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/aosguard-darwin-arm64"
      sha256 "dd316aa3c9b965109188b516b5a7cf1c6215e272bb4c22ce7502b7e8b773183b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0d25c6c788048bd2d0b3d85089e5f4eae38f5050ccebf8e290ec354511502edb"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/aos-linux-amd64"
      sha256 "4987011ce2910f4974d4fe56de366da3072685662a9f7459edc7eccad68eec42"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/aoscompose-linux-amd64"
        sha256 "4987011ce2910f4974d4fe56de366da3072685662a9f7459edc7eccad68eec42"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/aosguard-linux-amd64"
        sha256 "e70609e22eaae21e73318e0af11abaf62c5639c3f0c607301b4d8bf4cbe32220"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/treehouse-linux-amd64"
        sha256 "d1b3cabd6c99e930cff6dbb1255f30e131488952b524307ab13233433f4b7556"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/aos-linux-arm64"
      sha256 "1f027c0b5eb333ea5b3969b288b978114fcec96a5bedc0688f512dcc0a13dd9f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/aoscompose-linux-arm64"
        sha256 "1f027c0b5eb333ea5b3969b288b978114fcec96a5bedc0688f512dcc0a13dd9f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/aosguard-linux-arm64"
        sha256 "8461cb7e208a1742c64640bbc8700a97f72e2475e12d186feaea01165fc716ac"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.827.0/treehouse-linux-arm64"
        sha256 "75d1b68d311bef99c927477e5dbdaab123c6e662514d577e5a2456824b6268f6"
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
