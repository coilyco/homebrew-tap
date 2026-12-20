class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1027.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/aos-darwin-arm64"
    sha256 "8c5b77c3adb6bb583b8d37057c4044fc7056a4ca516b20a2929adb44a42977df"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/aoscompose-darwin-arm64"
      sha256 "8c5b77c3adb6bb583b8d37057c4044fc7056a4ca516b20a2929adb44a42977df"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/aosguard-darwin-arm64"
      sha256 "fa38291cd216d9abd59171510cbec3b51207065e6b0c95c37619101fe3989eca"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c08991d2d045205e0776517d37a43ebb52688e0ec685008be6a974bd858f80e6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/aos-linux-amd64"
      sha256 "39e96d5f1cfd153a8310b3f838010fd2f423220ee005477dcbd85ffdde567893"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/aoscompose-linux-amd64"
        sha256 "39e96d5f1cfd153a8310b3f838010fd2f423220ee005477dcbd85ffdde567893"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/aosguard-linux-amd64"
        sha256 "ab2641a666377442d0624404e7f90c9a4f107132cc7e92a3c9b57b77a40107f5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/treehouse-linux-amd64"
        sha256 "780d51dbb0e3e795670ccbca09480f30a315d7b5a447f9bc00ad2d5faf756cef"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/aos-linux-arm64"
      sha256 "37160a371f55ffc197413300da857451783bd5afae8ecde7ed9069793d97d4cf"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/aoscompose-linux-arm64"
        sha256 "37160a371f55ffc197413300da857451783bd5afae8ecde7ed9069793d97d4cf"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/aosguard-linux-arm64"
        sha256 "8366a61bf388a819d1a0462eb7773354f8119231e99e36b220f63c8fce2258c0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1027.0/treehouse-linux-arm64"
        sha256 "4ec3c389fa71d76a52b078fd340c0b21e58a59ac4fad37799fc849d8314d29c1"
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
