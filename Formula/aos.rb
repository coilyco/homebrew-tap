class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.901.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/aos-darwin-arm64"
    sha256 "53eb4fff3a95a81a8f9d842b19eca085f60dd2755038d51ae1b8aa3074e4c611"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/aoscompose-darwin-arm64"
      sha256 "53eb4fff3a95a81a8f9d842b19eca085f60dd2755038d51ae1b8aa3074e4c611"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/aosguard-darwin-arm64"
      sha256 "f87e3e71742dcb8a81f56ae62f41f68ef5a9e8aa919e17a06e6e2473df7aa4f3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5e2d2d6696f148f04f32e6065e5aab546bc8cbffc2249d0116b761afeb354f43"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/aos-linux-amd64"
      sha256 "ffbc3c7eb5a28c3cf28299406cefbffd144358fb19b2b0e8660661ce28c7a1ad"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/aoscompose-linux-amd64"
        sha256 "ffbc3c7eb5a28c3cf28299406cefbffd144358fb19b2b0e8660661ce28c7a1ad"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/aosguard-linux-amd64"
        sha256 "3cf00005c589f4eb7d9545e073d061ca7e79508b199be8de29f26a69805e2a8f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/treehouse-linux-amd64"
        sha256 "db65f184863191ca08c78b6fcaa2dfa85f7cba2b0b9ecc7079a7a648037309ba"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/aos-linux-arm64"
      sha256 "c235f1d1d8fb209d8f0a758af3027e7b50d92f2c7a5d3be299cbda0a76c02477"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/aoscompose-linux-arm64"
        sha256 "c235f1d1d8fb209d8f0a758af3027e7b50d92f2c7a5d3be299cbda0a76c02477"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/aosguard-linux-arm64"
        sha256 "45d3557d9e859098a135e4df6dbe5f0bd96964961dfc5d85652631090ca7c9a2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.901.0/treehouse-linux-arm64"
        sha256 "272698425e4cd9e63908999731c8f151ba1c2ba7895ba13ebdc811b23bac4e2c"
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
