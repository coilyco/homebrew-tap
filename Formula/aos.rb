class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1048.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/aos-darwin-arm64"
    sha256 "614e5a19a621e7b6a6e1a34686e51fdc94eb9a53f53d69482b0adbdac90561de"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/aoscompose-darwin-arm64"
      sha256 "614e5a19a621e7b6a6e1a34686e51fdc94eb9a53f53d69482b0adbdac90561de"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/aosguard-darwin-arm64"
      sha256 "faa78b90f8945fc4f4a963baf04a89f49d4ac3264779b4f154635d4c5ae37e30"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "993b2598b6e84a666d93d7c8f7754d92e8d474f53a13e1862b53fd9d5133b4b5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/aos-linux-amd64"
      sha256 "8be71d878d868bb118247d08f8b106db8261264db7ac577220f54174b63b56f3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/aoscompose-linux-amd64"
        sha256 "8be71d878d868bb118247d08f8b106db8261264db7ac577220f54174b63b56f3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/aosguard-linux-amd64"
        sha256 "48addc0de72373f23db03c0581cef37fe8c7fd06877942f88ecb4d59f7da982e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/treehouse-linux-amd64"
        sha256 "1e75ed417e8c98114638d7b8a3729c3158ee19dcb3dcd59ba8387db4d7ef6c62"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/aos-linux-arm64"
      sha256 "5d3eba4b2c03829151223911ce829eb12aca19098207d3ea7835c207cab52a17"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/aoscompose-linux-arm64"
        sha256 "5d3eba4b2c03829151223911ce829eb12aca19098207d3ea7835c207cab52a17"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/aosguard-linux-arm64"
        sha256 "e89bacf68668748e41256019c1481cd53cc4e346526198b07ec8716c74e400ba"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1048.0/treehouse-linux-arm64"
        sha256 "a4321eb273625defa88b5d147b7b946f8b6e978c83e284886a85746b85887856"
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
