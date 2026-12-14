class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.915.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/aos-darwin-arm64"
    sha256 "6ce8198871b3db01cbbd6013767ac6d87593e26f3bb30751713411e751a1dc4e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/aoscompose-darwin-arm64"
      sha256 "6ce8198871b3db01cbbd6013767ac6d87593e26f3bb30751713411e751a1dc4e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/aosguard-darwin-arm64"
      sha256 "f47cdd8c7ed32d348ad66d9d8db0bac6946041d05501087752f10f3cf5ba1fce"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6282023ddac0cfe29838637cbae207e5980f25868884afce437fae8b5a214c11"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/aos-linux-amd64"
      sha256 "6ea7fc279999fc3298824fe1a3aac4aa34dd4292664dc5d1ab637194e4eff4fb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/aoscompose-linux-amd64"
        sha256 "6ea7fc279999fc3298824fe1a3aac4aa34dd4292664dc5d1ab637194e4eff4fb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/aosguard-linux-amd64"
        sha256 "8792bed9a97ba896e6b127784883ec904e1f2efbe04db093d1048e40d4073708"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/treehouse-linux-amd64"
        sha256 "7862fabed7ae8d6a3e75b4068db2e7c96f5a30b8d7dc646f5bb3bf6c3e51c6aa"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/aos-linux-arm64"
      sha256 "babcbb69cc62a47c899b9578ebf1868d74e277321ef58eb1ab1879b1e33eca69"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/aoscompose-linux-arm64"
        sha256 "babcbb69cc62a47c899b9578ebf1868d74e277321ef58eb1ab1879b1e33eca69"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/aosguard-linux-arm64"
        sha256 "3d358bd9b8e9954d486e099c465c3da2f7943a4b1c3c4f7e940793cc5259d76e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.915.0/treehouse-linux-arm64"
        sha256 "c347ef1b66a876ff7afc4173b73d567e7d3ce092a4d91a073ba494d7f66c62eb"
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
