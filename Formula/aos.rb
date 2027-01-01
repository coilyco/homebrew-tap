class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1197.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/aos-darwin-arm64"
    sha256 "474572cd4c89f2d030ad75e7412fd77b3e519a0622994f05744284d8190cc489"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/aoscompose-darwin-arm64"
      sha256 "474572cd4c89f2d030ad75e7412fd77b3e519a0622994f05744284d8190cc489"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/aosguard-darwin-arm64"
      sha256 "f37347c5a06d5667bfd2e330e12993f6560317f7ca5b7197d28c194e64aea8b4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6299502a33eb12ffc9c08217111caa74f950112c39c53d37f57cb4aaf0eb8347"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/aos-linux-amd64"
      sha256 "8649bfe804087baf2a8aa76ad2a74d6df85cef63ba5f35daa85d6730a57238c7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/aoscompose-linux-amd64"
        sha256 "8649bfe804087baf2a8aa76ad2a74d6df85cef63ba5f35daa85d6730a57238c7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/aosguard-linux-amd64"
        sha256 "00c99ded3d6a011cf08f03559c8f824395c9007481c9099ff83f51ac2955af6c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/treehouse-linux-amd64"
        sha256 "75ff4535ec17eaae69ebb39411ce923a4805b14dd79a12fabfbbcf8a72213873"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/aos-linux-arm64"
      sha256 "22c571112223f670c45b0979bff69d9792f6e96988b64e87b77ad6fbeebdf7e6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/aoscompose-linux-arm64"
        sha256 "22c571112223f670c45b0979bff69d9792f6e96988b64e87b77ad6fbeebdf7e6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/aosguard-linux-arm64"
        sha256 "20c69f9aca3a38670310098cc43787af3ef171ebbc25c5f147de6b82393e42a3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1197.0/treehouse-linux-arm64"
        sha256 "f3a15bb15b28dc692e5437f13908b0f3c7c8b4912b31f3e95ced7df8a6bf8926"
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
