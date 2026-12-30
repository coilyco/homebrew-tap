class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1183.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/aos-darwin-arm64"
    sha256 "a04eb50ec5588cf3fec6c47aadb3883fdd4ee80af86ff28354193096248ef798"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/aoscompose-darwin-arm64"
      sha256 "a04eb50ec5588cf3fec6c47aadb3883fdd4ee80af86ff28354193096248ef798"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/aosguard-darwin-arm64"
      sha256 "477d88bc33b542b5138405d55dcbaa8df9392db7e7745e8a9e5c71a6da859c9b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6bb555bf5f3c38a0bc569ccf8dab64c941155eb420d75fe92743477d1cf1de05"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/aos-linux-amd64"
      sha256 "9c57f1429021bec333d7e1bbc3a65d02fd8ed4b06d2d3ad303e8a5b43a3d24a6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/aoscompose-linux-amd64"
        sha256 "9c57f1429021bec333d7e1bbc3a65d02fd8ed4b06d2d3ad303e8a5b43a3d24a6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/aosguard-linux-amd64"
        sha256 "bf3175381f6191e7506b85b2e118d3eabd9a1265a9d08c20de4e93233b4c4321"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/treehouse-linux-amd64"
        sha256 "734aa57b456d96ff8c71a09ea0560b4afcdae93852ee0e83e631bf501d1ce2ec"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/aos-linux-arm64"
      sha256 "d95819e88e7cd27dabb8b0b9a4e83b41e5b87365105bba475b09d0975917a2dd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/aoscompose-linux-arm64"
        sha256 "d95819e88e7cd27dabb8b0b9a4e83b41e5b87365105bba475b09d0975917a2dd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/aosguard-linux-arm64"
        sha256 "474664c453717358dcb5380192c169137bb33a41dcf77848cada63ea7bff986d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1183.0/treehouse-linux-arm64"
        sha256 "4e210063f6d9fab32f1ddea8023d4df8d8003dbc67576e6a7288a63c56e67884"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
