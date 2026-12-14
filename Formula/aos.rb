class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.894.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/aos-darwin-arm64"
    sha256 "9103cadefa6cec74b7a1dcf58d4516a26ce3b93b8f28158204208fa1dc4643bc"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/aoscompose-darwin-arm64"
      sha256 "9103cadefa6cec74b7a1dcf58d4516a26ce3b93b8f28158204208fa1dc4643bc"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/aosguard-darwin-arm64"
      sha256 "3c8ec7aaba19fd8b1e50edf90e3a9732bea5a8dcb3475c89ecc45c78b06b4cb4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c47bf50ba1008a75bc8fce4d381d9e053e8ef49a71ac97a661be570688055b3c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/aos-linux-amd64"
      sha256 "32d8bfa7a62d37606dc2ca106f561a59b01a61304e3da007bf987ca285c31367"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/aoscompose-linux-amd64"
        sha256 "32d8bfa7a62d37606dc2ca106f561a59b01a61304e3da007bf987ca285c31367"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/aosguard-linux-amd64"
        sha256 "af303debb5f5b4104fc75c186e57f46904c3872eb29305ffacd8096d61cd6894"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/treehouse-linux-amd64"
        sha256 "40b8771297e4aa6c32e1541a23fca6698d54a00ccec0c8daa9d373a869c43a39"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/aos-linux-arm64"
      sha256 "4915c934c5c570f4853ff6e3499b1f3669787c97613f89b619d6f3b30689fb3d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/aoscompose-linux-arm64"
        sha256 "4915c934c5c570f4853ff6e3499b1f3669787c97613f89b619d6f3b30689fb3d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/aosguard-linux-arm64"
        sha256 "1625a4bd149f15908d7fa86f3df8c88866cd7a1b8c8ec5ebf21614c597349d16"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.894.0/treehouse-linux-arm64"
        sha256 "297cb84d2c658dc01f69f76072268aef7b513296645cc24e5adf729251fa4d31"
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
