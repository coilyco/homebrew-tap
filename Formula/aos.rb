class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1165.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/aos-darwin-arm64"
    sha256 "0d93fafef3b2b6d238ae5bf2deadce5e5bfea1ea329757ac0cb51de217e9a33f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/aoscompose-darwin-arm64"
      sha256 "0d93fafef3b2b6d238ae5bf2deadce5e5bfea1ea329757ac0cb51de217e9a33f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/aosguard-darwin-arm64"
      sha256 "7328db7c7599552ac10abc3b90e7a273034fcd7730895015b17479483bedf419"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "14cf99f3305f521df357b4f6f7431b77e07e49ecb7c69730bf745e6b002ca877"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/aos-linux-amd64"
      sha256 "425939822ae1b11b7cd03b77f1b31490cfb2c1dd12e73c254bb922dc806aee39"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/aoscompose-linux-amd64"
        sha256 "425939822ae1b11b7cd03b77f1b31490cfb2c1dd12e73c254bb922dc806aee39"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/aosguard-linux-amd64"
        sha256 "58539fd0447f901e976f53da5114094620acf318c0e6b41c38f551dca3bee9c6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/treehouse-linux-amd64"
        sha256 "4404f63c8e9bcd0eb8c58ddb0eb131a1fc070628b09645202b50b45a422b5685"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/aos-linux-arm64"
      sha256 "9fd83296a35d867a456ca0aeb69a8b2b9289bd1540bb5f0295d60537307d28aa"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/aoscompose-linux-arm64"
        sha256 "9fd83296a35d867a456ca0aeb69a8b2b9289bd1540bb5f0295d60537307d28aa"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/aosguard-linux-arm64"
        sha256 "f585ecb5e08dc073e4bdac3069c25b27e396fac1724a7dea6e609cfe2f12f36e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1165.0/treehouse-linux-arm64"
        sha256 "07cbc4da11d7111c02f9b228ee5344ad4045f64383443c3b1fe12182755e49dc"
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
