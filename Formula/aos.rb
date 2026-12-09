class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.807.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/aos-darwin-arm64"
    sha256 "90a94b4de25217605beef49b0257b38692e1efa289a66bd5457a9a79ff2d4b1d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/aoscompose-darwin-arm64"
      sha256 "90a94b4de25217605beef49b0257b38692e1efa289a66bd5457a9a79ff2d4b1d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/aosguard-darwin-arm64"
      sha256 "9ad5595062125357e79aba8df670328bc5b39d9227a90f06a71de8e621dbdbb0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "be061a65df255f60b510f0cd05c1471bb5736a7a784b6b64b8f8fa07df171f9a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/aos-linux-amd64"
      sha256 "ffdbf7580c3df8a23a3e319878a917f6e9f5536bd8fd2de9a6555c77ccfaee6f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/aoscompose-linux-amd64"
        sha256 "ffdbf7580c3df8a23a3e319878a917f6e9f5536bd8fd2de9a6555c77ccfaee6f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/aosguard-linux-amd64"
        sha256 "75cfb658d4ac36b557bc59e98fb562b82b3305f474edee78f394fb92a905dfdf"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/treehouse-linux-amd64"
        sha256 "788b2947a3fb1b65af74dcf8f6b4a09529b159f511ce30f25b0c9bd50ffac1d8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/aos-linux-arm64"
      sha256 "b09a1f30b9fdf39c85f89d174bc6bbda291417f63fa25980abf7218e7eceeb60"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/aoscompose-linux-arm64"
        sha256 "b09a1f30b9fdf39c85f89d174bc6bbda291417f63fa25980abf7218e7eceeb60"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/aosguard-linux-arm64"
        sha256 "b749b4aa4311b3ad2e1b7931e6414d7a8999ae7f318f0f3f6eb62bc9f2b89ad0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.807.0/treehouse-linux-arm64"
        sha256 "8bfe78c88a8ca2720768b696762d419593cfa91fc71aecbf8c56200d231dddaf"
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
