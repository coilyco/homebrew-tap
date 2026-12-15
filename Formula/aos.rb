class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.964.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/aos-darwin-arm64"
    sha256 "6fe2346f0c396f59f76396757c2ab055c4a80c9fdea84f764dc5322fb6143110"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/aoscompose-darwin-arm64"
      sha256 "6fe2346f0c396f59f76396757c2ab055c4a80c9fdea84f764dc5322fb6143110"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/aosguard-darwin-arm64"
      sha256 "56f5a4738f96e51429a2f17382fbac1b3f7fe0dfe7ab83ba83195498b73172c9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "068b53c4258e4b62b5a6eca530b15341e0a055798267a8be638293a4b8aecc22"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/aos-linux-amd64"
      sha256 "2e7cc58495b00a4b216f2017a5796840078e481b4dd40bdc58c7f6edb745af0a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/aoscompose-linux-amd64"
        sha256 "2e7cc58495b00a4b216f2017a5796840078e481b4dd40bdc58c7f6edb745af0a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/aosguard-linux-amd64"
        sha256 "4195c741a97db65ea456ad8ab7ab18546d1460041229212fe125030f1ed04d6e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/treehouse-linux-amd64"
        sha256 "a4a4b03f54481a64b58718edae7aa07f94e224c4da5acbaf323636e6319eb16b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/aos-linux-arm64"
      sha256 "253a205a31684ac66ba7861ee723582b5e7311be9ac0c6584d823d775daeee6f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/aoscompose-linux-arm64"
        sha256 "253a205a31684ac66ba7861ee723582b5e7311be9ac0c6584d823d775daeee6f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/aosguard-linux-arm64"
        sha256 "5c8519d1f23625745fc88213479fb30d3760723f70fb817bfd738ed7ff597a2f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.964.0/treehouse-linux-arm64"
        sha256 "2624c9bae6646c2eb95876cda236cb8be5be6f35d7d53a9b0d75bfcf6b5ce32e"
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
