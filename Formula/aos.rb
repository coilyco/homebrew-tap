class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1080.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1080.0/aos-darwin-arm64"
    sha256 "5d4652b6d5e951c8186485c7311cfb8a9f2b97de2c41de47c6a4fcf27c39d986"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1080.0/aoscompose-darwin-arm64"
      sha256 "5d4652b6d5e951c8186485c7311cfb8a9f2b97de2c41de47c6a4fcf27c39d986"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1080.0/aosguard-darwin-arm64"
      sha256 "36997646652dce4d0eb50a3fb391247a71f8556ae1058f513982548fcf2fab8c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1080.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "34c1e154593584a0bd3f7616c1ae5415105c9bfd271fc4c090019c8d744b660a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1080.0/aos-linux-amd64"
      sha256 "0d8d63dc8978a76483d200b1ac0fbc3ae4b5b3e8c9045d54760e7b648fcf84f2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1080.0/aoscompose-linux-amd64"
        sha256 "0d8d63dc8978a76483d200b1ac0fbc3ae4b5b3e8c9045d54760e7b648fcf84f2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1080.0/aosguard-linux-amd64"
        sha256 "3b98e0bb9aa8d6ed4e2927a8696973da4f8e7f2280702c62322827efb854de49"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1080.0/treehouse-linux-amd64"
        sha256 "3b61ceaac8047d089b034e1ad18676876e93e08dfef69820068d8579c5078a0b"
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
