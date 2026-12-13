class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.840.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/aos-darwin-arm64"
    sha256 "7e439765e734d7e72ccc50afd6080312a34579ac5bc53c3375735035530d2634"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/aoscompose-darwin-arm64"
      sha256 "7e439765e734d7e72ccc50afd6080312a34579ac5bc53c3375735035530d2634"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/aosguard-darwin-arm64"
      sha256 "6a5b5dfc5cffccc70578a550844cf07fcfd444f23aa73e19da66a8734e9e4745"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fa3c7c9bc0b9196a79442e6dc604424d21a207a63f930ac6b7a202635ae6b428"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/aos-linux-amd64"
      sha256 "ae813ef1a750f20b6d142b688754b6da014f8ee328b3e343f99daef88e7f179c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/aoscompose-linux-amd64"
        sha256 "ae813ef1a750f20b6d142b688754b6da014f8ee328b3e343f99daef88e7f179c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/aosguard-linux-amd64"
        sha256 "0ee2a5250d634c587bad8dad64eeb90440c6517a2a0e71a0118bdc0f523b990d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/treehouse-linux-amd64"
        sha256 "ee9c4af0d6718a024d27133c63ca9f740b060320004700916c02c6dc0e1950fe"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/aos-linux-arm64"
      sha256 "ec7f7d0c77d4c5976a68117db18170de2fbdd2679b34ea3d4c9951070aaec971"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/aoscompose-linux-arm64"
        sha256 "ec7f7d0c77d4c5976a68117db18170de2fbdd2679b34ea3d4c9951070aaec971"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/aosguard-linux-arm64"
        sha256 "64702961dea4f06853ffee9962dc323dd2f8417c8aaeac1bde97ec9ae007d839"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.840.0/treehouse-linux-arm64"
        sha256 "6d81487abf4e9ca074e742ec5e0bc478c2ab273b603ddd48e36f65d468a72b75"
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
