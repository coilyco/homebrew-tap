class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1008.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/aos-darwin-arm64"
    sha256 "e7037077c88985002ac1c0a62719b01b1f873394357d99beaf5f5609439f9147"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/aoscompose-darwin-arm64"
      sha256 "e7037077c88985002ac1c0a62719b01b1f873394357d99beaf5f5609439f9147"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/aosguard-darwin-arm64"
      sha256 "f981750c4a7bf31fc90737ee06449ce31ea37cf8794f53a5f7974a86e641197b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "863fcf79dfb4a805e5f5db502b76e6c58600371a80314b7cace726660b19154d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/aos-linux-amd64"
      sha256 "a9590cd8fb4fcb4aac053f9fc41e19edb95cc706eeb8f93083c1f4a1052c78ca"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/aoscompose-linux-amd64"
        sha256 "a9590cd8fb4fcb4aac053f9fc41e19edb95cc706eeb8f93083c1f4a1052c78ca"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/aosguard-linux-amd64"
        sha256 "ffdaa521cea9f67760f37c458d0c7706ad98e4f505f98b4209dee98931527f30"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/treehouse-linux-amd64"
        sha256 "eda6c091e0b1796b248f358d006709d117e07af0639a5d53926417542fff5271"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/aos-linux-arm64"
      sha256 "061d195cbafd545dbb209a4ea8b458d2ee694e88923d701d6e331721a8572ad2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/aoscompose-linux-arm64"
        sha256 "061d195cbafd545dbb209a4ea8b458d2ee694e88923d701d6e331721a8572ad2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/aosguard-linux-arm64"
        sha256 "f626b21e17739128263e94539c53d7bf4c3dc3d29aceb41d266d92d65c75acd7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1008.0/treehouse-linux-arm64"
        sha256 "1705ac9bffde78ddc091fd25393f97e42ca1c1653082885ae0c2b62b9a4bf53d"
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
