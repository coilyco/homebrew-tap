class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1107.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/aos-darwin-arm64"
    sha256 "0d52ba275daa2125a2b008d48b68c81ad1c67243898da24449bf7bb21ae03078"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/aoscompose-darwin-arm64"
      sha256 "0d52ba275daa2125a2b008d48b68c81ad1c67243898da24449bf7bb21ae03078"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/aosguard-darwin-arm64"
      sha256 "15f52beaae7e6625d39affa18946fe0a01c9e86cee9549958dcb25f7470bdd95"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c6f5083a4e8524de7ab62669fc1c321aeef3cb08e076d087bda1831d1dbaccc7"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/aos-linux-amd64"
      sha256 "7960ff9b946d859838acaa66c67a085e8df4bf3009df9cb5da6f93aaf147535a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/aoscompose-linux-amd64"
        sha256 "7960ff9b946d859838acaa66c67a085e8df4bf3009df9cb5da6f93aaf147535a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/aosguard-linux-amd64"
        sha256 "0cc3b134f6b03e1caf33056c6d9ea44df6863153144dcbad78a04da0c2a1f716"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/treehouse-linux-amd64"
        sha256 "9a51111c34e87d4cbb571b639f4c43cd1269281cb18b5b54d492705db848fb5b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/aos-linux-arm64"
      sha256 "07642cfaaf4749096f2d519a682269748c29b8bcd78b6ee85d219e3b8f398121"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/aoscompose-linux-arm64"
        sha256 "07642cfaaf4749096f2d519a682269748c29b8bcd78b6ee85d219e3b8f398121"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/aosguard-linux-arm64"
        sha256 "548e2cd948d4581135845d20370d94c28867190767abdbae9f7a60dde9968fae"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1107.0/treehouse-linux-arm64"
        sha256 "338d61cf8fc3f5bdc68b0b3b97aa6fd5d96459da1ad45727f2785b281ce0bbc3"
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
