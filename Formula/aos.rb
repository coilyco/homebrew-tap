class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1111.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/aos-darwin-arm64"
    sha256 "dee78df3a9aa410819ae6a14c25438ac8db8bfe794c2df66893da915cd874e88"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/aoscompose-darwin-arm64"
      sha256 "dee78df3a9aa410819ae6a14c25438ac8db8bfe794c2df66893da915cd874e88"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/aosguard-darwin-arm64"
      sha256 "d0088b55c5d80b48280df33b696282325c68a6ad744c461d83f8a45c8c58e0e0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ac8dfb9f208bc66efbfc1c519ac467af4eb519c7edea4742d6a4e10d7027ff76"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/aos-linux-amd64"
      sha256 "bc44ea88dc3e0d62953309dda69d0b38bbd4c897a89b3cc141faef64ec01614b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/aoscompose-linux-amd64"
        sha256 "bc44ea88dc3e0d62953309dda69d0b38bbd4c897a89b3cc141faef64ec01614b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/aosguard-linux-amd64"
        sha256 "05e867e2603a149df71664fef138ccb8b3080e7b6feb7f7d082f2d3151a1f09f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/treehouse-linux-amd64"
        sha256 "86b7decc15a90ad7025a796efd83a255044df9eb42798b138f39cee351f932c1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/aos-linux-arm64"
      sha256 "f96b07df60d4739f73162a2553866626ef3635806e1bbff29830c8e81ccbec86"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/aoscompose-linux-arm64"
        sha256 "f96b07df60d4739f73162a2553866626ef3635806e1bbff29830c8e81ccbec86"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/aosguard-linux-arm64"
        sha256 "3412ab8450db511b7fab69bb63954effec62f2cfdcaad4652cc5b947fbce0a32"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1111.0/treehouse-linux-arm64"
        sha256 "45eb244d3bc5315c806950d9ab1cdcca8c748ab68f261dedbca9d8112801bcd1"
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
