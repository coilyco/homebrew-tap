class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1000.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/aos-darwin-arm64"
    sha256 "3094c7898b0431a397d066fc3cbfe7cbd0986c74d2fdeb22fcfc92ed27bcedbe"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/aoscompose-darwin-arm64"
      sha256 "3094c7898b0431a397d066fc3cbfe7cbd0986c74d2fdeb22fcfc92ed27bcedbe"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/aosguard-darwin-arm64"
      sha256 "02d3053ce3b1225c1fbe4530dd2038ba8787ac063231686ac93a400df038eecc"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4cca8c30b03158f1b148ef5e41ae4dbe236f8ae8074c07db16223082f4c46a5b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/aos-linux-amd64"
      sha256 "44830f433fc4a26bacbed2a00981386dd24ae9e7dfdcfad3195d175638e18537"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/aoscompose-linux-amd64"
        sha256 "44830f433fc4a26bacbed2a00981386dd24ae9e7dfdcfad3195d175638e18537"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/aosguard-linux-amd64"
        sha256 "6ca120236d06ea5d2dbda749346e8a3d3104b8e166871581add4372d4fec3f8b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/treehouse-linux-amd64"
        sha256 "4bfdc112e41ae69fae34cb7c4cb7636b37923e57d21d03355cbc0c68c818b285"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/aos-linux-arm64"
      sha256 "385aaf9702e928a70892e2fd81bf4359c47687794bd861e36ee854352b0b73eb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/aoscompose-linux-arm64"
        sha256 "385aaf9702e928a70892e2fd81bf4359c47687794bd861e36ee854352b0b73eb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/aosguard-linux-arm64"
        sha256 "4593feba1dbd66e26cbd21f51920937213cdbc28c43583f0cb72716394872014"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1000.0/treehouse-linux-arm64"
        sha256 "89ad5a13b5f512b450c183bb341b30297953d90275a9e1ad314149f9e8081b34"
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
