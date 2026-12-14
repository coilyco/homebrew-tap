class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.902.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/aos-darwin-arm64"
    sha256 "0a940c636cd78e4430f1d225c8aca0f25d56ce1983fea3a60f71937e0c471b16"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/aoscompose-darwin-arm64"
      sha256 "0a940c636cd78e4430f1d225c8aca0f25d56ce1983fea3a60f71937e0c471b16"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/aosguard-darwin-arm64"
      sha256 "bc3a96d0f2d560280102717b02c4f58ccdd0455a282051991ab3c413a69d6f5e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ac7953f03f343223deeaf627baa4fb450e510aa2a7c57ec5733904b73df5860f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/aos-linux-amd64"
      sha256 "03e40f2d12871e5b972dfac29bd9e4c89d9d6e7f7ce32dd16baa187140803367"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/aoscompose-linux-amd64"
        sha256 "03e40f2d12871e5b972dfac29bd9e4c89d9d6e7f7ce32dd16baa187140803367"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/aosguard-linux-amd64"
        sha256 "46ed65727cc8f16fc7028af04d1bbafa3097ab906a4d00ed678c7ec4fbd5238b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/treehouse-linux-amd64"
        sha256 "2cfbf698feaba31ff584500e5ae3bfed13c106032b8c417db2a237c0589a95ee"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/aos-linux-arm64"
      sha256 "f045e9bd7546e4c4fa9ad52e58350ffbd4336245acab36ae2d80515ff42722e1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/aoscompose-linux-arm64"
        sha256 "f045e9bd7546e4c4fa9ad52e58350ffbd4336245acab36ae2d80515ff42722e1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/aosguard-linux-arm64"
        sha256 "3bcc72af9aedd5327429015cbcd38f9716ec577b648e89eed087e3f58ab3d8c5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.902.0/treehouse-linux-arm64"
        sha256 "f92ea9f177b65bb2d71b8e31c766b13de4e0550338fc009366aede27b2a5831c"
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
