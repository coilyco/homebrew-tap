class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.733.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/aos-darwin-arm64"
    sha256 "054d4a63b69901211041c580582bdc1e7085f5330e4941ccbb91518c7d34424b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/aoscompose-darwin-arm64"
      sha256 "054d4a63b69901211041c580582bdc1e7085f5330e4941ccbb91518c7d34424b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/aosguard-darwin-arm64"
      sha256 "23ad543773175266b697a525da061bfd2b0190fe44a10f925bc824f7c8aca883"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4fdd1663a02460000b36c7886c76fc835dd95bc1753dfd2f6ee2bcd708399a9d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/aos-linux-amd64"
      sha256 "85ddb53224842a46432cd25968d8c474a4d1a08cb10cdba86bf6300f53473e9b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/aoscompose-linux-amd64"
        sha256 "85ddb53224842a46432cd25968d8c474a4d1a08cb10cdba86bf6300f53473e9b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/aosguard-linux-amd64"
        sha256 "496ab917c31c5d6ed45cdcf26b404b5bcfbacac72c3c328daa6c5522e089f557"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/treehouse-linux-amd64"
        sha256 "a53ab84f35dba3bfb623a1772a1c1414792030408068d6bad95bec4145e6748b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/aos-linux-arm64"
      sha256 "0033d4fe6c8f3ae78789ee3c3c8d105d880469df29c60132fed483741391b94e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/aoscompose-linux-arm64"
        sha256 "0033d4fe6c8f3ae78789ee3c3c8d105d880469df29c60132fed483741391b94e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/aosguard-linux-arm64"
        sha256 "6ce821fcbac1c081c21450787486590ac66a22ec98835d1baac673f07ff6e3b7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.733.0/treehouse-linux-arm64"
        sha256 "43fc7eeeb9c261f4e61f076a21bba0886ac7999efea69fb86c4e106cfade5de4"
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
