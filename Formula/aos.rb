class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1207.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/aos-darwin-arm64"
    sha256 "69af9eed580cdcd71bca70785ab33e78a278184575be2fcfedabc295e11c19a0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/aoscompose-darwin-arm64"
      sha256 "69af9eed580cdcd71bca70785ab33e78a278184575be2fcfedabc295e11c19a0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/aosguard-darwin-arm64"
      sha256 "9d32f0749afb566342d19c1c626cf744b1d580acb2d518ec5c09835284b1b225"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "cea13cc4c629734c153f6144487d66393c2315e4afde15c483fe05da95f336ba"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/aos-linux-amd64"
      sha256 "6a6759b64f141be6b672eb27f267167f97108904ff1451ed73580bb7e9082354"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/aoscompose-linux-amd64"
        sha256 "6a6759b64f141be6b672eb27f267167f97108904ff1451ed73580bb7e9082354"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/aosguard-linux-amd64"
        sha256 "2e7e306c1936163687d99a2476622114a498eed3801b9d21bc57e3262f28578c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/treehouse-linux-amd64"
        sha256 "c772e4f182699d61d16c4d703f49129b46e430b52490290cd994a80b228be8a1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/aos-linux-arm64"
      sha256 "da4f95ed1aa263f0c31f2d94188568acddc9c9b4e524e3d1fe0f78a5df632114"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/aoscompose-linux-arm64"
        sha256 "da4f95ed1aa263f0c31f2d94188568acddc9c9b4e524e3d1fe0f78a5df632114"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/aosguard-linux-arm64"
        sha256 "d68f3be7e1302cbb21ccbf392ff40a1903205b6deff8a2945d381d4ac369e048"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1207.0/treehouse-linux-arm64"
        sha256 "1d3e16764b8ad4d366a4752f2d5a22c6ee6fc759b4f1010801a699804524b450"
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
