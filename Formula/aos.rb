class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1003.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/aos-darwin-arm64"
    sha256 "e1bf2aed79ece4daebd2049e51e60f90c86eb1ebb0d252192a436a4489dd53e0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/aoscompose-darwin-arm64"
      sha256 "e1bf2aed79ece4daebd2049e51e60f90c86eb1ebb0d252192a436a4489dd53e0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/aosguard-darwin-arm64"
      sha256 "d0e30d932d8306d7f78374339b4e82865b83fd1238d0d4e00d33ffdf3943545b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3c8415d6d442990fdd72b65f636d605626e30328b89447a08f9661c37430d15b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/aos-linux-amd64"
      sha256 "c94f0516e4552551ad6969cc9466e8c9bfa8925b112c4e3b67d32a1af7d3726f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/aoscompose-linux-amd64"
        sha256 "c94f0516e4552551ad6969cc9466e8c9bfa8925b112c4e3b67d32a1af7d3726f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/aosguard-linux-amd64"
        sha256 "b28d4c5079f2ef511fdefd53c57fe708dc1d6208ec91e1ca0ea6794906902528"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/treehouse-linux-amd64"
        sha256 "82dc5efdb61b3fd65d35f9d1585ac7a796f9e35622405bbbff73c7961b75d646"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/aos-linux-arm64"
      sha256 "c16d1255ec0650bd9099ce8388368f6b71d496c55b7ea901344092917b1b8942"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/aoscompose-linux-arm64"
        sha256 "c16d1255ec0650bd9099ce8388368f6b71d496c55b7ea901344092917b1b8942"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/aosguard-linux-arm64"
        sha256 "9346c85fc97ef9ec877e48fadd77d0154e2f1a349fe8da113b1d411e11561000"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1003.0/treehouse-linux-arm64"
        sha256 "fd510891b14ca91c40ee8ae8b3027bfec960662d054970b88f68bf08a5de6b6a"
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
