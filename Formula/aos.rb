class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.905.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/aos-darwin-arm64"
    sha256 "e2cc390328c45ec4ba96b3d342f3a6e0c40841717b7e67403e7c97ca8df97ee2"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/aoscompose-darwin-arm64"
      sha256 "e2cc390328c45ec4ba96b3d342f3a6e0c40841717b7e67403e7c97ca8df97ee2"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/aosguard-darwin-arm64"
      sha256 "399c620f926817ee23653c62e688ccdeec45fa7bcc17e75b493e3923e6d911e7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "95fa77903e974ce52914b50c002c2cdab8688b33cee8a59349cb0c6245c861b3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/aos-linux-amd64"
      sha256 "4ad18064a859104b4793e64a46d904e5bd6a34a114a99918ff62031292379889"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/aoscompose-linux-amd64"
        sha256 "4ad18064a859104b4793e64a46d904e5bd6a34a114a99918ff62031292379889"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/aosguard-linux-amd64"
        sha256 "0f71803650fd963fc6070e08005f7feba257e08c0ef8b9dc45c5789b9ed163b6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/treehouse-linux-amd64"
        sha256 "0f20bb16f96e2c89ff5996c811f0c4688e3c29766e981d8f54709eca320c9632"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/aos-linux-arm64"
      sha256 "f63a68e2eb9a9238e24f5603ed85185f0c37d2e6ed0564ecab5a3494a90f1b37"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/aoscompose-linux-arm64"
        sha256 "f63a68e2eb9a9238e24f5603ed85185f0c37d2e6ed0564ecab5a3494a90f1b37"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/aosguard-linux-arm64"
        sha256 "ad240195c74910d10bf4250024899ff0e6c9755c5c85454e467e4b8f1bd65d58"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.905.0/treehouse-linux-arm64"
        sha256 "6a1b9b75c8c0665c8bca7a19cc944165122ec671c6633de1f7fe3a699d772f4c"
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
