class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1173.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/aos-darwin-arm64"
    sha256 "659865a7439e972dfb47256c5904111b371d81f1308636a56f2a1e369b3f196c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/aoscompose-darwin-arm64"
      sha256 "659865a7439e972dfb47256c5904111b371d81f1308636a56f2a1e369b3f196c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/aosguard-darwin-arm64"
      sha256 "7f783b704abdb5d97323b0a206e9e1900f737a51c035012d733fb4ffaa5bbfeb"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6d04c75e86b7e6e511b16fc2479bde541122dc6abef6be023fb664d05b406c6b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/aos-linux-amd64"
      sha256 "305cbf848d7a6288494aacac971c291d5dbf7e2632c08d73e87b0febb41d2bcb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/aoscompose-linux-amd64"
        sha256 "305cbf848d7a6288494aacac971c291d5dbf7e2632c08d73e87b0febb41d2bcb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/aosguard-linux-amd64"
        sha256 "9d5d3be317d509c539966256de9b7ba26db598fb7b2c18b15e1dfa935888c5df"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/treehouse-linux-amd64"
        sha256 "5863fac3160282f1cc3fdcc5ef60e1a6d4eae4a43dd44bcf77b5c05452bfc4bb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/aos-linux-arm64"
      sha256 "1b4cff50653bf507de3fdbee4cc5f0a7dcab11be0f41327d48a7d898a315d46d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/aoscompose-linux-arm64"
        sha256 "1b4cff50653bf507de3fdbee4cc5f0a7dcab11be0f41327d48a7d898a315d46d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/aosguard-linux-arm64"
        sha256 "0870dfb79aeb0350d15544aa6069e495b78c56c83d26a1b9d550bc6b0efad375"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1173.0/treehouse-linux-arm64"
        sha256 "57f039eae0943bbfe6a4393edb970de11b926395e55f10ade3db05d71fee2e91"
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
