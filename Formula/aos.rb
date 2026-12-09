class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.791.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/aos-darwin-arm64"
    sha256 "9730657b3e271b087ca1a18fef52d066ab1a8bb4362610a0cd95aaa5ced52d46"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/aoscompose-darwin-arm64"
      sha256 "9730657b3e271b087ca1a18fef52d066ab1a8bb4362610a0cd95aaa5ced52d46"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/aosguard-darwin-arm64"
      sha256 "4d86b9fc60122ee8a75fbe415a837550dcc263b74eb939e47617c6fa2f1e3ccb"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "469c09ab1db647cade1e08900506649e5b5dac2b84f29575f417787f50a3a935"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/aos-linux-amd64"
      sha256 "6c83e542594c8841e673e2bf80366e2a7575b5b18454e47d8a951b148f29906c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/aoscompose-linux-amd64"
        sha256 "6c83e542594c8841e673e2bf80366e2a7575b5b18454e47d8a951b148f29906c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/aosguard-linux-amd64"
        sha256 "b1d5a8089c4185ab743290309c2b34005fe2f2ea3ad544c6879ebd21e7e94208"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/treehouse-linux-amd64"
        sha256 "e4022e1232fe72bcbe34347f3a0fe1612607340574b48eef28113e9dcbad15f1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/aos-linux-arm64"
      sha256 "d77b79cff13885651dbc9123e9804ddf493737110d8b8882fa2b9c74889a03d6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/aoscompose-linux-arm64"
        sha256 "d77b79cff13885651dbc9123e9804ddf493737110d8b8882fa2b9c74889a03d6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/aosguard-linux-arm64"
        sha256 "9c827b032f5bd19887da48dd790daf959fe6183548ac95bdc7718783415a4a56"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.791.0/treehouse-linux-arm64"
        sha256 "e936cb526eefb3bebf0d8173712ac1fb83aa895bb228100b50908b95fe04781f"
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
