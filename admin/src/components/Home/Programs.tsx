const programs = [
  {
    title: "Full Stack Development",
    category: "DEVELOPMENT",
    description:
      "Learn frontend, backend, databases and build complete web applications.",
    duration: "3–6 Months",
  },
  {
    title: "AI / ML",
    category: "ARTIFICIAL INTELLIGENCE",
    description:
      "Explore machine learning, AI concepts and intelligent applications.",
    duration: "3–6 Months",
  },
  {
    title: "Data Analytics",
    category: "DATA & ANALYTICS",
    description:
      "Develop skills in data analysis, visualization and reporting.",
    duration: "3–6 Months",
  },
  {
    title: "UI / UX Design",
    category: "DESIGN",
    description:
      "Learn user research, wireframing and modern interface design.",
    duration: "3–6 Months",
  },
];

export default function Programs() {
  return (
    <section className="programs-section" id="programs">

      <div className="programs-heading">
        <span>OUR PROGRAMS</span>
        <h2>Explore Our Programs</h2>
        <p>
          Choose your learning path and develop
          skills that prepare you for the industry.
        </p>
      </div>

      <div className="programs-grid">

        {programs.map((program, index) => (
          <div className="program-card" key={index}>

            <span className="program-category">
              {program.category}
            </span>

            <h3>{program.title}</h3>

            <p>{program.description}</p>

            <div className="program-card-bottom">
              <span>{program.duration}</span>

              <a href="/login">
                Explore →
              </a>
            </div>

          </div>
        ))}

      </div>

    </section>
  );
}   