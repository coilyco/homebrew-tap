class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1028.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/aos-darwin-arm64"
    sha256 "deb12ae1d578a170993c43b015e811945e1c5dc84882f6348be43a6a938cbf19"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/aoscompose-darwin-arm64"
      sha256 "deb12ae1d578a170993c43b015e811945e1c5dc84882f6348be43a6a938cbf19"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/aosguard-darwin-arm64"
      sha256 "958366d0cfd8b8207f498c1bf610ef53cbd18e362a0b810d8edcbe925ea95596"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8310a2ad86a2c43a5ba2ebe7cb80dd1174e369e2ebd2b677c87eabee5e43ad6a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/aos-linux-amd64"
      sha256 "fe39ab9701588517409317e15b9d1e6aa4895034c47afc237a56d354279a90c5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/aoscompose-linux-amd64"
        sha256 "fe39ab9701588517409317e15b9d1e6aa4895034c47afc237a56d354279a90c5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/aosguard-linux-amd64"
        sha256 "ff3c43a410f34ca08531bd4f7fb6a1266a64da22c8533442a48696e6d59cec34"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/treehouse-linux-amd64"
        sha256 "c8fdbe9299bbdfe6ec21feaeede3c01b9f54e7c45f45fddaa7a707470029c4f4"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/aos-linux-arm64"
      sha256 "92de7cd1f8c7899858375647896800aa57e19dce197bac0113859d1cc9a878ae"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/aoscompose-linux-arm64"
        sha256 "92de7cd1f8c7899858375647896800aa57e19dce197bac0113859d1cc9a878ae"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/aosguard-linux-arm64"
        sha256 "335a2103fbecdc3382cba6e65c7b59f15f86ad6488e71d26df3d1f904fe5130b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1028.0/treehouse-linux-arm64"
        sha256 "b7fc14f5ecfb06a4ed8de4a786827c6739001859dfcb6457c7430ad82aa160be"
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
