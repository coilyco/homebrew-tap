class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.844.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/aos-darwin-arm64"
    sha256 "978859b2018e7cd4da7578207f86b9bfa5b6b79d1f4fefea1faa1f78e80b5437"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/aoscompose-darwin-arm64"
      sha256 "978859b2018e7cd4da7578207f86b9bfa5b6b79d1f4fefea1faa1f78e80b5437"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/aosguard-darwin-arm64"
      sha256 "142673783e1bfa6cfe6a9cd15a4f146af530581690c8de7395702da4b49c9a62"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "58621eafeef475ecd1df82a5b4d0c76df6d4076ba8f594133b3b15b53f22546f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/aos-linux-amd64"
      sha256 "53d86a8f9482d2a95cff11ae263ee8b0bf570983068d4a4b148b4a310c93c849"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/aoscompose-linux-amd64"
        sha256 "53d86a8f9482d2a95cff11ae263ee8b0bf570983068d4a4b148b4a310c93c849"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/aosguard-linux-amd64"
        sha256 "0bd6fc1275a7ff5c733df3792f25479223af84fe1204c323ee440cfedc6af4a6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/treehouse-linux-amd64"
        sha256 "ee50a0d41d56d9a51834ca3323ff47dbad4a5ac8ec9e34743e08d33323051867"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/aos-linux-arm64"
      sha256 "6c6e0b6bb3fc4e01e992ccc7d4d0363157fe2d32aac89b98cce9fab8180be27c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/aoscompose-linux-arm64"
        sha256 "6c6e0b6bb3fc4e01e992ccc7d4d0363157fe2d32aac89b98cce9fab8180be27c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/aosguard-linux-arm64"
        sha256 "e065d38c4e1e22fc1d7f95735dbbb74242cedc0f76f11f0c5fa29524ff4e3f40"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.844.0/treehouse-linux-arm64"
        sha256 "5ddd00874e1acc31d3632666a6f0b1705e6a32641fa8471f45198076380f8dcc"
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
