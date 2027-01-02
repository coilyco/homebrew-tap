class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1212.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/aos-darwin-arm64"
    sha256 "0526077ea169828110039e7775ac79f1f0c9446ea7bc4465e6ea1e966332f049"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/aoscompose-darwin-arm64"
      sha256 "0526077ea169828110039e7775ac79f1f0c9446ea7bc4465e6ea1e966332f049"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/aosguard-darwin-arm64"
      sha256 "604eb18a373f50c49cc7de4c6c984aecdb683438f3628c362bcc5496d8e7f4ac"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8bd995bce7873f8dff579d3f11637f7ce2222375d93eb2d9d028f384a56b8651"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/aos-linux-amd64"
      sha256 "845bccf895a0e681787ff47575eff29e04bf132d53edda0a223555272dd25409"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/aoscompose-linux-amd64"
        sha256 "845bccf895a0e681787ff47575eff29e04bf132d53edda0a223555272dd25409"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/aosguard-linux-amd64"
        sha256 "270939c2dd0a537d3cce0870d68501870bd2d90d71bea3833a7dc4e38bfaea9e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/treehouse-linux-amd64"
        sha256 "f369babd423a1467665258326584a7e0f654d6e72771e625a990b63de9c7ad34"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/aos-linux-arm64"
      sha256 "0f4edeb13a0f17280fbfe340abdb7832f58b66cd256d3444a870efd980a5713b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/aoscompose-linux-arm64"
        sha256 "0f4edeb13a0f17280fbfe340abdb7832f58b66cd256d3444a870efd980a5713b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/aosguard-linux-arm64"
        sha256 "a9582398b3e82bb87e0e451353624a22e6a7e9732150b5a380a74e5ac00646ed"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1212.0/treehouse-linux-arm64"
        sha256 "4149268a898db2ec4d75d63a67dbcb4630c2ff0203de13fd5d8016446c8bc937"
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
