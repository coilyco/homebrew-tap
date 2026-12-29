class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1163.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/aos-darwin-arm64"
    sha256 "d4eddbc1f0b9c6f5c6f7c50a872fd2a701b0c66401f27d8588586022d0a26692"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/aoscompose-darwin-arm64"
      sha256 "d4eddbc1f0b9c6f5c6f7c50a872fd2a701b0c66401f27d8588586022d0a26692"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/aosguard-darwin-arm64"
      sha256 "01419e43ad1385493e1d0e9fcf7f9f6a2d11de7087bb115e88f1f8bc8951d9a8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3a66f578e45e7d0b874084be8667a0b6fd69f674e53dcca0be538d1015e8cfb4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/aos-linux-amd64"
      sha256 "84eedbae0e6e78928cf8de5720837aaa4b7ef303b1189cfb69e713f9b8927616"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/aoscompose-linux-amd64"
        sha256 "84eedbae0e6e78928cf8de5720837aaa4b7ef303b1189cfb69e713f9b8927616"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/aosguard-linux-amd64"
        sha256 "38d15df25e28eb6a11a5322bd486fc3afb7e2102c6f4698f949b549090a62860"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/treehouse-linux-amd64"
        sha256 "981b99291d75ae3dff36749496eebf3b99971a1c5cd69decbacb3ad99862abd9"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/aos-linux-arm64"
      sha256 "3d20e5e0dd32094daa8af5c091ae81de1ef13ff1a4145049094359dfaa7531c0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/aoscompose-linux-arm64"
        sha256 "3d20e5e0dd32094daa8af5c091ae81de1ef13ff1a4145049094359dfaa7531c0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/aosguard-linux-arm64"
        sha256 "3ef2e9d551a44ee99e914d42431b0dcfbd2251f1cd8b3c6a4c030c95e5854cc5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1163.0/treehouse-linux-arm64"
        sha256 "19fef4c2fd4f8dc862d9b4da186f94c7ec1ce220e7d0105fda88c069ba6aeb3e"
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
