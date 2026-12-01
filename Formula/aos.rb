class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.748.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/aos-darwin-arm64"
    sha256 "0aa0a706eed2e795f441562cbf237577413b9e33cb7f787bc4ce923ae42f0db4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/aoscompose-darwin-arm64"
      sha256 "0aa0a706eed2e795f441562cbf237577413b9e33cb7f787bc4ce923ae42f0db4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/aosguard-darwin-arm64"
      sha256 "7bca3585418c031f3b1a42000f2b4e91dffdcee017660b19875d943980628784"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f974f6874b59530c789e022bdf8772c517d19a54116a76edcec0f616c9baba2a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/aos-linux-amd64"
      sha256 "c8d8145cccc7a0510cebb5c566cba377e5a14e97bd5e5a228a6e254c7b5d43b0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/aoscompose-linux-amd64"
        sha256 "c8d8145cccc7a0510cebb5c566cba377e5a14e97bd5e5a228a6e254c7b5d43b0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/aosguard-linux-amd64"
        sha256 "a194be80a867b0dc8c371d9ff4c398271f3c449e2cd4c0639d7d7248fa5906a6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/treehouse-linux-amd64"
        sha256 "6517835a3bfdc16b5df80c459c16083dbf3b821901ce0f7a6e9f9a5b0c2ac84f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/aos-linux-arm64"
      sha256 "1ede3dddf034e9d16be1c3e22df12da31664cd02360ef217b83d81b57ba2b549"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/aoscompose-linux-arm64"
        sha256 "1ede3dddf034e9d16be1c3e22df12da31664cd02360ef217b83d81b57ba2b549"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/aosguard-linux-arm64"
        sha256 "cb8598d31000f202fe142083ccfb75d5ee7b2b107f1c0ee2fb08b4309f4f13b7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.748.0/treehouse-linux-arm64"
        sha256 "bf94d0740bbe479c157a838a8c49320f0663ad2ac9ef1f303f0b81c27259482c"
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
