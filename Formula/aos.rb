class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1117.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/aos-darwin-arm64"
    sha256 "ca21603c3380155d6c06f541dfd47c23e814919ff02f7e100f17e42a84382c0a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/aoscompose-darwin-arm64"
      sha256 "ca21603c3380155d6c06f541dfd47c23e814919ff02f7e100f17e42a84382c0a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/aosguard-darwin-arm64"
      sha256 "cba2bec8494ca6f59e77029f6b4f1477a7098e0b6e7bb4d886dad14e0ce8b608"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4100eb38739ac7cf479413a68ed13d9d8f09bbdeab9f107c09141ae8d8463501"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/aos-linux-amd64"
      sha256 "1760dfbc754936d085d68806f92a5b7460bbb40b43e303659ce7711de66aba90"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/aoscompose-linux-amd64"
        sha256 "1760dfbc754936d085d68806f92a5b7460bbb40b43e303659ce7711de66aba90"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/aosguard-linux-amd64"
        sha256 "7ee70664ac0533c3fbfb21df0fa6aa56ba5bdd3e2a201f8c50102cf29fa9fe6c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/treehouse-linux-amd64"
        sha256 "dc08a8652b95dadf591ba01aa77c8dbba58b923aeab291fd216604f262c1609f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/aos-linux-arm64"
      sha256 "8bb71913bab35bcad8da9bc0640b1973ae0ab697bd5d25787b388c6e769bdf8c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/aoscompose-linux-arm64"
        sha256 "8bb71913bab35bcad8da9bc0640b1973ae0ab697bd5d25787b388c6e769bdf8c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/aosguard-linux-arm64"
        sha256 "66b3b6ea1b558b61a83023db4b4e4803b106c01c415d735227fa8aa096653c48"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1117.0/treehouse-linux-arm64"
        sha256 "92344ffb2e5dce7d79020f553c24d277421163a18cf798f2b4f8b0812ac2bc8c"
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
