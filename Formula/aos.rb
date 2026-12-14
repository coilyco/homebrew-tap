class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.849.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/aos-darwin-arm64"
    sha256 "2ea624461cdcc1cadbb03c5f69a99fc3da20a4c61b078210d1fa5e9c57952ab2"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/aoscompose-darwin-arm64"
      sha256 "2ea624461cdcc1cadbb03c5f69a99fc3da20a4c61b078210d1fa5e9c57952ab2"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/aosguard-darwin-arm64"
      sha256 "92b69cf28b92f566bcc1b64ab35bb2cbca69af62e63d0db5b4b4abfb685150cb"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8ee861266da29e1600da5df03e68410cfade7374efa368831f7b89ae6831d9ef"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/aos-linux-amd64"
      sha256 "fcf4322d78d4705e0857a330d994dd2d5e57549beb69643213e5d64c654e59e5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/aoscompose-linux-amd64"
        sha256 "fcf4322d78d4705e0857a330d994dd2d5e57549beb69643213e5d64c654e59e5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/aosguard-linux-amd64"
        sha256 "95fe0787d1bc4058013d11417935d908930908ab252768d945502f49ab287a8c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/treehouse-linux-amd64"
        sha256 "b9be961ff7b6a296a48d10e324d29f2ee19eca7c1f9f5dc7fbbb85a5b3644a7d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/aos-linux-arm64"
      sha256 "4bf3126f739fcefc6c26612ff72c96c0f414a9b1722da222247ddeb2b4a650bd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/aoscompose-linux-arm64"
        sha256 "4bf3126f739fcefc6c26612ff72c96c0f414a9b1722da222247ddeb2b4a650bd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/aosguard-linux-arm64"
        sha256 "3f56ba57e91dadff0d403723f100418f6e0325958f645f161d773a02832dbe5f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.849.0/treehouse-linux-arm64"
        sha256 "544f0cc826f3cfcfff84ae82e21bdf3116d6c7871e73a3af05a5fc19dffaeb56"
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
