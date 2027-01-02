class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1199.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/aos-darwin-arm64"
    sha256 "57cef1b9e643fb15fef7f83cc2565f4ea82007260855288436f21ae3134602be"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/aoscompose-darwin-arm64"
      sha256 "57cef1b9e643fb15fef7f83cc2565f4ea82007260855288436f21ae3134602be"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/aosguard-darwin-arm64"
      sha256 "bd82b66a2729c6c6dee96fd2653431dc3781cf312b65558426ecf448fa41511a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7486465365b0c4675a9ab54daf5cad72bde7aa7bb89c9e8ef4af45d903f02ff4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/aos-linux-amd64"
      sha256 "81be3b77ad379f325fd10540fc86735a3006bef45ecc716887581c687fb6a6d7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/aoscompose-linux-amd64"
        sha256 "81be3b77ad379f325fd10540fc86735a3006bef45ecc716887581c687fb6a6d7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/aosguard-linux-amd64"
        sha256 "a970235e4da5dd2a7d5954f7d4b5d717d25ff932e0253652de7e9e2b4b11f6d5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/treehouse-linux-amd64"
        sha256 "1ce562f6ad43be805d03ea53389f3a3e9d7cf360eb888f4bdb58bb0439cf3591"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/aos-linux-arm64"
      sha256 "af5026e73781ff00a8af4415fea0b4d8649ca8f826b9377be05a43878d413bc1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/aoscompose-linux-arm64"
        sha256 "af5026e73781ff00a8af4415fea0b4d8649ca8f826b9377be05a43878d413bc1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/aosguard-linux-arm64"
        sha256 "a8d4fe37ad66cc897ac20b8a69b804e836526cac90f41ced7dcf995eb81d0bef"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1199.0/treehouse-linux-arm64"
        sha256 "ac5c804c7220851305bbdfedbd6fcd26bf92cbf25e1ecfb5a751e5c4fc1b5ef8"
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
