class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1031.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/aos-darwin-arm64"
    sha256 "b5ce9804874046e5b55eb6189fe96f0448454798742241bf9e88b429efecd301"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/aoscompose-darwin-arm64"
      sha256 "b5ce9804874046e5b55eb6189fe96f0448454798742241bf9e88b429efecd301"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/aosguard-darwin-arm64"
      sha256 "5eb7642703ed9227dd0022af5b2d1421345dd1e09d915dc2d1ab7141598e0bed"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "cf2bbce49dd12925779a90adf2366f9936e9fc1fabd9947fdc45e1074d89b699"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/aos-linux-amd64"
      sha256 "467ea52dd7fea52fc7ff91211fa946de36be0148e05a927786174da0fa68f1b1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/aoscompose-linux-amd64"
        sha256 "467ea52dd7fea52fc7ff91211fa946de36be0148e05a927786174da0fa68f1b1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/aosguard-linux-amd64"
        sha256 "c981c4abb15f4154e021cf1da3e954e77eb3440eb65c7bfec3eca41a212d4f94"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/treehouse-linux-amd64"
        sha256 "bbc6ccf47b418563544cc220feb06552ab558956858476b2d78ec85537a838f7"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/aos-linux-arm64"
      sha256 "7b66de11ce8c0b02ffd769e04816c394d4e5a39d8ab819876d5d19301ed25c1d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/aoscompose-linux-arm64"
        sha256 "7b66de11ce8c0b02ffd769e04816c394d4e5a39d8ab819876d5d19301ed25c1d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/aosguard-linux-arm64"
        sha256 "9ebab498a15605c12f3ec84f9e8bfcb1712d712707be34bd9e62ec523f5e8337"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1031.0/treehouse-linux-arm64"
        sha256 "c454824aa0fa475ffcd7387788ca4c764f0db2fc7af7429701ea76037dee2b28"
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
