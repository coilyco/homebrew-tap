class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1182.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/aos-darwin-arm64"
    sha256 "05e478f862c0c19af3837a66b2997f57de1b7e552870b71a830ccfc352ca9351"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/aoscompose-darwin-arm64"
      sha256 "05e478f862c0c19af3837a66b2997f57de1b7e552870b71a830ccfc352ca9351"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/aosguard-darwin-arm64"
      sha256 "22d858dee9ba68bc77a227779688822a49adeeb2c40b57ee5d6accba2397eaea"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "05b14fc3bfe163e9bf5d41ccac85ff8e423766a08a08f8188420841e7cee5cc6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/aos-linux-amd64"
      sha256 "87719667fe12097f638e39f5fb311350b5cca408d2dbdb71c1f7ac6cebde62f1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/aoscompose-linux-amd64"
        sha256 "87719667fe12097f638e39f5fb311350b5cca408d2dbdb71c1f7ac6cebde62f1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/aosguard-linux-amd64"
        sha256 "6bb235afd2363531573a3751ae023ab9c02a77fde397bfd5549f3bd396c3e699"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/treehouse-linux-amd64"
        sha256 "aa73b5fe11f4b8a7814cff8e4435c892b55673cc79353b9fdfb1559140409783"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/aos-linux-arm64"
      sha256 "0abef408f86d285e47981ddd12dd2831feadc7e526da220d9f7a3a603aa6e6a8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/aoscompose-linux-arm64"
        sha256 "0abef408f86d285e47981ddd12dd2831feadc7e526da220d9f7a3a603aa6e6a8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/aosguard-linux-arm64"
        sha256 "c9775cb323103fe4852c481b54b7d2d392726eb9e1bb835983514886baaa3e7c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1182.0/treehouse-linux-arm64"
        sha256 "29d4419d1e1ee85a2d4af428286ee381eb357aa235e7f30ba25678fee7eb7428"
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
