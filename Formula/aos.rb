class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.736.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/aos-darwin-arm64"
    sha256 "297fadd316beabdf01147c607319a2623d961788eacb0825f11f74e4646e21d0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/aoscompose-darwin-arm64"
      sha256 "297fadd316beabdf01147c607319a2623d961788eacb0825f11f74e4646e21d0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/aosguard-darwin-arm64"
      sha256 "de78583a6cfca7cc54249167faf8b3a7bd5bb3409fae4154ef723d1c392ca7c1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3e136eaa676bd56f7bf96a4d4edab27f3bcb9b21336cfdaec34898a83213e95f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/aos-linux-amd64"
      sha256 "521a4a921e6b9dd50157f128c6fdddcd9220c9147cf4c1714f0617b7c1533cfe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/aoscompose-linux-amd64"
        sha256 "521a4a921e6b9dd50157f128c6fdddcd9220c9147cf4c1714f0617b7c1533cfe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/aosguard-linux-amd64"
        sha256 "e8c31d76f5e36ea1029b59e3a42e3e7623fc72b136588379208eccff0906de0f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/treehouse-linux-amd64"
        sha256 "5f574c031426a9e681baf4e8bf145a4c38cd422d3c2b0aaea5cf9f670ce7a8fe"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/aos-linux-arm64"
      sha256 "59a155649678f1d3ae227abfd7c94691a55706f6ceed03be924a83214a7c64ac"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/aoscompose-linux-arm64"
        sha256 "59a155649678f1d3ae227abfd7c94691a55706f6ceed03be924a83214a7c64ac"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/aosguard-linux-arm64"
        sha256 "6e6fee98ad3130eebc887aee5f0ac1a4cfd375c3fed50582e1a5216efed6452d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.736.0/treehouse-linux-arm64"
        sha256 "b872b1fe83bf885b3760b252fdc8a40094b093b61a1d3983a22cb77b40e53e06"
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
