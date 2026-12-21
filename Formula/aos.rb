class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1055.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/aos-darwin-arm64"
    sha256 "287bd82735aaa0999d880cbf122703b3b30a6aac30a94ed65a194a89a86ef63b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/aoscompose-darwin-arm64"
      sha256 "287bd82735aaa0999d880cbf122703b3b30a6aac30a94ed65a194a89a86ef63b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/aosguard-darwin-arm64"
      sha256 "4fdbf0c35c932abeba81b0ca47ea8b769f23452469f57f20bce62297e89dc9a1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c98c8a63543bf704e0aaadff37e6913994f005f3fd65647d13e34e0adfdceef6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/aos-linux-amd64"
      sha256 "26f9180b3b4d00fde8be2b26e95d136cc07e330110e5b9a5f807761792f7d701"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/aoscompose-linux-amd64"
        sha256 "26f9180b3b4d00fde8be2b26e95d136cc07e330110e5b9a5f807761792f7d701"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/aosguard-linux-amd64"
        sha256 "ef65f4af1f9e8179360d9eefe2babc822d569a0d46e77146fd19fa8dd87ec144"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/treehouse-linux-amd64"
        sha256 "1e80cb3ebe93006b6f7c1688eccaaa2a598bd5b8ae3d60b222c21b35ff4cebbe"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/aos-linux-arm64"
      sha256 "06d8693809b5d536034dc19754d23ae4342f83ece632bf242bc511d62194deca"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/aoscompose-linux-arm64"
        sha256 "06d8693809b5d536034dc19754d23ae4342f83ece632bf242bc511d62194deca"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/aosguard-linux-arm64"
        sha256 "ebb0771c145a6cf9a2ec17746b4b7c1d9f322b07d71627b319f6cc16cbd97a7f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1055.0/treehouse-linux-arm64"
        sha256 "33cba10db356876c1073d15041eb6c7d2e5c4b9303c4e7e8f40ae8ba5b7ca179"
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
