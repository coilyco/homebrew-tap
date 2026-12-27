class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1085.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1085.0/aos-darwin-arm64"
    sha256 "f9b8ae874e3b87c9e72a8b4746bb9fd3f204aa823812c1b3825bec39a7bdd01f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1085.0/aoscompose-darwin-arm64"
      sha256 "f9b8ae874e3b87c9e72a8b4746bb9fd3f204aa823812c1b3825bec39a7bdd01f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1085.0/aosguard-darwin-arm64"
      sha256 "5e6c319aaa26264a2a50d089e37389030c994ed86c3c06d5d7e76907a706c19d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1085.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "66805d70cd8d469325c9570c501e8eec34957af716eb65410b5a11c2f07f93f6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1085.0/aos-linux-amd64"
      sha256 "8074b3d4199901a7e9746e74739b391af1ed080a0165e6364f7c9b96cfba6f55"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1085.0/aoscompose-linux-amd64"
        sha256 "8074b3d4199901a7e9746e74739b391af1ed080a0165e6364f7c9b96cfba6f55"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1085.0/aosguard-linux-amd64"
        sha256 "f038e72ae61d4a5da2a1a91359c004a5cb1d7623bcbab942735486a48fec3c90"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1085.0/treehouse-linux-amd64"
        sha256 "0cb16942e9ebcada0dbf37a259961bbeb671361b0fb26635ea3e0d507ee6c68a"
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
