class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.804.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/aos-darwin-arm64"
    sha256 "677cac1a61494c280aaa8bd1d574df90d68b164302bb7dcfa500bebc5e4c590d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/aoscompose-darwin-arm64"
      sha256 "677cac1a61494c280aaa8bd1d574df90d68b164302bb7dcfa500bebc5e4c590d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/aosguard-darwin-arm64"
      sha256 "61923c6ffd896ed2f520a949d3a046fcab12a8f1a4eb847d53535ce394ffc83a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "59db4106b26887dba7ce2a4f5821255fc7835908fafa3a20df751a6a41f7007a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/aos-linux-amd64"
      sha256 "33aafe81b188aa9f87203a8869816bc640e76448aa81fa20162d4ea91e765732"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/aoscompose-linux-amd64"
        sha256 "33aafe81b188aa9f87203a8869816bc640e76448aa81fa20162d4ea91e765732"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/aosguard-linux-amd64"
        sha256 "3e0130d5797c308a5d7a2dd0448605de20a1a1c66156b5d80bc5d8d49875a44a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/treehouse-linux-amd64"
        sha256 "d27fedfbb8900335fdb377d1fe5dd6002ca5d7bd4fcf84ed3df8ea3a093a44a5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/aos-linux-arm64"
      sha256 "9cabaf9e523f9be22248d64883a2474535dd71cdf75e7cc44e9318e4130d6902"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/aoscompose-linux-arm64"
        sha256 "9cabaf9e523f9be22248d64883a2474535dd71cdf75e7cc44e9318e4130d6902"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/aosguard-linux-arm64"
        sha256 "03401ed8cabad121ddf88bf2f4d7960b42687bde67fe538f517ae4c8aea86103"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.804.0/treehouse-linux-arm64"
        sha256 "899cfcf291a24fe73483f32fc5e52b76f76388ebb05efa8a3f8f1c94c8af3aa1"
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
