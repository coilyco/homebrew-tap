class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1052.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/aos-darwin-arm64"
    sha256 "88b711d1da3ab49da4a0c23aa8fa40505611c2628f20a48198fd3116b5f9d0f7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/aoscompose-darwin-arm64"
      sha256 "88b711d1da3ab49da4a0c23aa8fa40505611c2628f20a48198fd3116b5f9d0f7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/aosguard-darwin-arm64"
      sha256 "6b8c0d69ae3701a1c1970b782d411b361471e7b9e66d840e68b447543bdd0151"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1fdbd6e134045d7815375c514d53fa13dc32049145dd0afc200a230ff7050655"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/aos-linux-amd64"
      sha256 "0a6ba31d5f6348d86306c10ff55e3cb4b67112809121768b2bcdfcba7d75c746"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/aoscompose-linux-amd64"
        sha256 "0a6ba31d5f6348d86306c10ff55e3cb4b67112809121768b2bcdfcba7d75c746"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/aosguard-linux-amd64"
        sha256 "c1e48194aa6bcd7fed7a4717b9a6bd3bcca6122a03dc6c22b2a9603d484cd259"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/treehouse-linux-amd64"
        sha256 "19e23941afd29da282b4386a9e608d30c3c815d8396e74e630678a06dd711788"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/aos-linux-arm64"
      sha256 "f91e6cc12d400dc5e8467719f4bbf6b81125fd4ab1cc87464a7d93ab0072080c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/aoscompose-linux-arm64"
        sha256 "f91e6cc12d400dc5e8467719f4bbf6b81125fd4ab1cc87464a7d93ab0072080c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/aosguard-linux-arm64"
        sha256 "6eb70cb96f6cb63aa09e4bcb2072f68aa4e78de08ac3603c6e720b3b741c4cac"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1052.0/treehouse-linux-arm64"
        sha256 "1ba592d8d692a40aa89b8148a1775c54ed4561eb82548ed8adc1a5059ecd52d2"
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
